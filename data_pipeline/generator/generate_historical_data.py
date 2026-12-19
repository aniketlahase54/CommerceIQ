"""CommerceIQ Day 4: generate validation, intermediate or full transaction CSVs.

Run from the project root:
    python data_pipeline/generator/generate_historical_data.py --profile full --seed 42

Reads existing master CSVs. Does not connect to MySQL or modify master files.
Uses a fixed seed, integer paise, monthly order cohorts and chronological
inventory events. Full mode streams 5,220,000 historical rows.
"""
from __future__ import annotations

import argparse
import csv
from collections import Counter, defaultdict
from datetime import datetime, timedelta
from decimal import Decimal
from pathlib import Path
from tempfile import TemporaryDirectory

import numpy as np
import pandas as pd

START = datetime(2024, 1, 1)
END = datetime(2026, 1, 1)  # exclusive cutoff
WEIGHTS = [0.9, 0.8, 0.9, 0.85, 0.9, 0.85, 1.0, 1.1, 1.2, 1.8, 1.6, 1.4]
MASTER_COUNTS = dict(zip(
    ['customers', 'customer_addresses', 'categories', 'brands', 'products',
     'product_variants', 'suppliers', 'warehouses', 'supplier_products'],
    [2000, 3000, 50, 100, 100, 200, 10, 10, 300]
))
# Column order matches the uploaded physical schema.
COLUMNS = {
    'orders': 'order_id customer_id address_id request_id order_date status total_amount',
    'order_items': 'order_item_id order_id variant_id warehouse_id quantity unit_price discount_amount',
    'payments': 'payment_id order_id transaction_reference payment_method payment_type amount status payment_date',
    'shipments': 'shipment_id order_id warehouse_id tracking_number courier_name shipment_date delivery_date status',
    'returns': 'return_id order_item_id quantity reason item_condition refund_amount return_date status',
    'inventory': 'warehouse_id variant_id on_hand reserved safety_stock updated_at',
    'inventory_movements': 'movement_id warehouse_id variant_id movement_type quantity_change reserved_change reference_type reference_id movement_date',
    'purchase_orders': 'purchase_order_id supplier_id warehouse_id order_date expected_delivery_date status total_amount',
    'purchase_order_items': 'purchase_order_item_id purchase_order_id variant_id ordered_quantity received_quantity unit_cost',
}
TARGET = dict(zip(COLUMNS, [6000, 18000, 6000, 5400, 600, 2000, 53830, 400, 2000]))


def require(condition, message):
    if not condition:
        raise ValueError(message)


def cents(value):
    return int(Decimal(str(value)) * 100)


def money(paise):
    return f'{paise // 100}.{paise % 100:02d}'


def read_master(folder, master_counts):
    master = {}
    for name, count in master_counts.items():
        path = folder / f'{name}.csv'
        require(path.is_file(), f'Missing master CSV: {path}')
        master[name] = pd.read_csv(path, keep_default_na=False)
        require(len(master[name]) == count, f'{name}: expected {count} master rows')
    return master


def generate(master, seed, factor=1):
    """Plan the business records, then replay inventory events in date order."""
    rng = np.random.default_rng(seed)
    data = {table: [] for table in COLUMNS}
    events = []
    # Events contain: timestamp, priority, warehouse, variant, type, deltas,
    # and the business record ID responsible for the change.
    def event(when, priority, warehouse, variant, kind, qty, reserved, ref, rid):
        require(START <= when < END, f'Out-of-range movement: {kind}')
        events.append((when, priority, warehouse, variant, kind, qty, reserved, ref, rid))

    def choose(values):
        return values[int(rng.integers(len(values)))]

    def day_between(start, stop):
        return start + timedelta(days=int(rng.integers((stop - start).days)))

    def append_payment(order, method, kind, amount, status, when):
        pid = len(data['payments']) + 1
        data['payments'].append((pid, order, f'CI-TXN-{pid:07d}', method,
                                 kind, amount, status, when))

    customers = sorted(map(int, master['customers'].customer_id))
    warehouses = sorted(map(int, master['warehouses'].warehouse_id))
    products = master['product_variants']
    variants = sorted(map(int, products.variant_id))
    prices = {int(r.variant_id): cents(r.selling_price)
              for r in products.itertuples(index=False)}
    addresses = defaultdict(list)
    for row in master['customer_addresses'].itertuples(index=False):
        addresses[int(row.customer_id)].append(int(row.address_id))
    require(all(addresses[c] for c in customers), 'Customer missing address')
    require(all(pd.to_datetime(master['customers'].created_at) <= START),
            'Master dates must be on or before 2024-01-01')

    # 20% of variants receive 80% of selection weight.
    popular = set(map(int, rng.choice(variants, size=len(variants)//5, replace=False)))
    popularity = np.array([0.8/len(popular) if v in popular
                           else 0.2/(len(variants)-len(popular)) for v in variants])
    loyal = set(map(int, rng.choice(customers, size=len(customers)//5, replace=False)))
    customer_weights = np.array([0.6/len(loyal) if c in loyal
                                 else 0.4/(len(customers)-len(loyal)) for c in customers])

    # Opening balances are explicitly recorded, not hidden constants.
    stock = {}
    for w in warehouses:
        for v in variants:
            opening = int(rng.integers(120, 181) if v in popular else rng.integers(30, 71))
            safety = int(rng.integers(8, 16))
            stock[w, v] = [0, 0, safety, START]
            event(START, 0, w, v, 'OPENING_STOCK', opening, 0, None, None)

    # Procurement: only source a SKU from its registered supplier.
    supplier_items = defaultdict(list)
    for row in master['supplier_products'].itertuples(index=False):
        supplier_items[int(row.supplier_id)].append(
            (int(row.variant_id), cents(row.supply_price),
             int(row.lead_time_days), int(row.minimum_order_quantity)))
    supplier_ids = sorted(s for s, items in supplier_items.items() if len(items) >= 5)
    require(bool(supplier_ids), 'No supplier with five distinct variant mappings')
    for po in range(1, 400 * factor + 1):
        supplier = choose(supplier_ids)
        w = choose(warehouses)
        when = day_between(START, END - timedelta(days=16)) + timedelta(hours=8)
        chosen = rng.choice(len(supplier_items[supplier]), size=5, replace=False)
        items = [supplier_items[supplier][int(i)] for i in chosen]
        receipt = when + timedelta(days=max(x[2] for x in items), hours=1)
        total = 0
        for v, cost, lead, moq in items:
            qty = moq * int(rng.integers(1, 4))
            item_id = len(data['purchase_order_items']) + 1
            data['purchase_order_items'].append((item_id, po, v, qty, qty, cost))
            total += qty * cost
            event(receipt, 1, w, v, 'PURCHASE_RECEIPT', qty, 0,
                  'PURCHASE_ORDER_ITEM', item_id)
        data['purchase_orders'].append(
            (po, supplier, w, when, receipt.date(), 'RECEIVED', total))

    # Finalized orders span 24 weighted monthly cohorts. Open statuses live
    # close to the cutoff, rather than remaining open for years.
    months = [datetime(y, m, 1) for y in (2024, 2025) for m in range(1, 13)]
    month_weights = np.array(WEIGHTS * 2)
    month_counts = rng.multinomial(5400 * factor, month_weights/month_weights.sum())
    closed = np.array(['DELIVERED']*(5100 * factor) + ['CANCELLED']*(300 * factor))
    rng.shuffle(closed)
    plan = []
    index = 0
    for month, count in zip(months, month_counts):
        next_month = (month.replace(day=28) + timedelta(days=4)).replace(day=1)
        last = min(next_month, END - timedelta(days=18))
        for _ in range(int(count)):
            when = day_between(month, last) + timedelta(hours=int(rng.integers(9, 18)),
                                                        minutes=int(rng.integers(60)))
            plan.append((when, str(closed[index])))
            index += 1
    for status, count, days in [('SHIPPED', 300, 3), ('CONFIRMED', 180, 2), ('PENDING', 120, 1)]:
        for _ in range(count * factor):
            when = END - timedelta(days=days, hours=int(rng.integers(1, 13)),
                                   minutes=int(rng.integers(60)))
            plan.append((when, status))
    plan.sort()
    cancel_failed = set(map(int, rng.choice(
        [i for i, (_, status) in enumerate(plan, 1) if status == 'CANCELLED'],
        size=120 * factor, replace=False)))

    # One dispatch scan per shipped unit. Categories, brands and warehouses
    # stay fixed, leaving 1,440 rows to reach 1M. Assign one extra unit to
    # 1,440 single-unit lines before shuffling. No placeholder ledger entries.
    extra_units = (factor - 1) * (50 + 100 + 10)
    shipped_qty = np.repeat([1, 2, 3], [5670 * factor - extra_units,
                                        6450 * factor + extra_units,
                                        4080 * factor])
    rng.shuffle(shipped_qty)
    dispatch_index = 0
    delivered_lines = []
    # Avoid converting large Python lists on each weighted draw.
    customers = np.asarray(customers)
    variants = np.asarray(variants)
    for oid, (when, status) in enumerate(plan, 1):
        customer = int(rng.choice(customers, p=customer_weights))
        address = choose(addresses[customer])
        w = choose(warehouses)  # one warehouse per order in this prototype
        method = 'COD' if status == 'SHIPPED' else choose(['UPI', 'CARD', 'NET_BANKING'])
        ship = delivery = None
        if status == 'DELIVERED':
            ship = when + timedelta(days=int(rng.integers(1, 4)))
            delivery = ship + timedelta(days=int(rng.integers(2, 8)))
        elif status == 'SHIPPED':
            ship = when + timedelta(days=1)
        total = 0
        # Promotion probabilities shift in Oct-Dec.
        probabilities = [0.45, 0.20, 0.22, 0.13] if when.month >= 10 else [0.65, 0.20, 0.12, 0.03]
        for variant in rng.choice(variants, size=3, replace=False, p=popularity):
            v = int(variant)
            if ship:
                qty = int(shipped_qty[dispatch_index])
                dispatch_index += 1
            else:
                qty = int(rng.integers(1, 4))
            unit = prices[v]
            band = int(rng.choice(4, p=probabilities))
            low, high = [(0, 0), (5, 10), (10, 20), (20, 30)][band]
            pct = int(rng.integers(low, high+1))
            discount = (qty*unit*pct + 50)//100
            net = qty*unit-discount
            total += net
            iid = len(data['order_items']) + 1
            data['order_items'].append((iid, oid, v, w, qty, unit, discount))
            if status != 'PENDING':
                event(when, 2, w, v, 'RESERVE', 0, qty, 'ORDER_ITEM', iid)
            if status == 'CANCELLED':
                event(when + timedelta(minutes=30), 3, w, v,
                      'CANCEL_RELEASE', 0, -qty, 'ORDER_ITEM', iid)
            elif ship:
                # Each physical unit is scanned once; the unit leaves on-hand
                # and reserved stock together, with no double subtraction.
                for scan in range(qty):
                    event(ship + timedelta(seconds=scan), 3, w, v,
                          'DISPATCH', -1, -1, 'ORDER_ITEM', iid)
                if delivery:
                    delivered_lines.append((iid, oid, v, w, qty, net, delivery, method))
        data['orders'].append((oid, customer, address, f'CI-REQ-{oid:07d}', when, status, total))
        if status in ('DELIVERED', 'CONFIRMED'):
            append_payment(oid, method, 'PAYMENT', total, 'SUCCESS', when + timedelta(minutes=5))
        elif oid in cancel_failed:
            append_payment(oid, method, 'PAYMENT', total, 'FAILED', when + timedelta(minutes=5))
        if ship:
            sid = len(data['shipments']) + 1
            data['shipments'].append((sid, oid, w, f'CI-TRACK-{sid:07d}', 'Synthetic Courier',
                                      ship, delivery, status))

    # Selected distinct delivered lines return one unit each. Only resellable
    # returns enter sellable stock; refund amount never exceeds line net.
    chosen = rng.choice(len(delivered_lines), size=600 * factor, replace=False)
    for j, idx in enumerate(chosen, 1):
        iid, oid, v, w, qty, net, delivered, method = delivered_lines[int(idx)]
        resellable = j <= 480 * factor
        when = delivered + timedelta(days=int(rng.integers(1, 8)), hours=1)
        refund = net // qty
        data['returns'].append((j, iid, 1, 'SIZE_OR_PREFERENCE' if resellable else 'DAMAGED',
                                'RESELLABLE' if resellable else 'DAMAGED', refund, when, 'COMPLETED'))
        append_payment(oid, method, 'REFUND', refund, 'SUCCESS', when + timedelta(minutes=1))
        if resellable:
            event(when, 4, w, v, 'RETURN_RESTOCK', 1, 0, 'RETURN', j)

    # Replay events by timestamp. Monthly boundaries retain the same balances.
    # Both supported profiles fit in memory. Do not extrapolate to full size.
    events.sort(key=lambda e: (e[0], e[1]))
    last_month = None
    month_events = 0
    for mid, (when, priority, w, v, kind, delta, rdelta, ref, rid) in enumerate(events, 1):
        month = when.strftime('%Y-%m')
        if month != last_month:
            if last_month is not None:
                print(f'Batch {last_month}: {month_events:,} inventory events')
            last_month, month_events = month, 0
        month_events += 1
        balance = stock[w, v]
        balance[0] += delta
        balance[1] += rdelta
        balance[3] = when
        require(balance[0] >= balance[1] >= 0,
                f'Insufficient inventory: {when} warehouse={w} variant={v}')
        data['inventory_movements'].append((mid, w, v, kind, delta, rdelta, ref, rid, when))
    print(f'Batch {last_month}: {month_events:,} inventory events')
    for (w, v), (hand, reserved, safety, updated) in stock.items():
        data['inventory'].append((w, v, hand, reserved, safety, updated))
    return data


# Monetary columns contain integer paise until CSV serialization.
MONEY_COLUMNS = {
    'orders': ['total_amount'], 'order_items': ['unit_price', 'discount_amount'],
    'payments': ['amount'], 'returns': ['refund_amount'],
    'purchase_orders': ['total_amount'], 'purchase_order_items': ['unit_cost'],
}


def validate(data, master_counts, targets, factor):
    """Check the generated counts plus key financial and stock invariants."""
    for table, expected in targets.items():
        require(len(data[table]) == expected, f'{table}: {len(data[table])} != {expected}')
        keys = [(r[0], r[1]) if table == 'inventory' else r[0] for r in data[table]]
        require(len(set(keys)) == expected, f'{table}: duplicate primary key')
    totals = Counter()
    for iid, oid, v, w, qty, unit, discount in data['order_items']:
        require(qty > 0 and 0 <= discount <= qty*unit, 'Invalid line amount')
        totals[oid] += qty*unit-discount
    paid = Counter()
    refunds = Counter()
    for pid, oid, ref, method, kind, amount, status, when in data['payments']:
        require(START <= when < END, 'Payment outside historical window')
        if status == 'SUCCESS':
            (paid if kind == 'PAYMENT' else refunds)[oid] += amount
    for oid, customer, address, request, when, status, total in data['orders']:
        require(totals[oid] == total, f'Order total mismatch {oid}')
        require(paid[oid] == (total if status in ('DELIVERED','CONFIRMED') else 0),
                f'Payment mismatch {oid}')
        require(refunds[oid] <= paid[oid], f'Excess refund {oid}')
    ledger = defaultdict(lambda: [0, 0])
    for mid, w, v, kind, delta, rdelta, ref, rid, when in data['inventory_movements']:
        b = ledger[w, v]
        b[0] += delta
        b[1] += rdelta
        require(b[0] >= b[1] >= 0, f'Invalid stock movement {mid}')
    for w, v, hand, reserved, safety, updated in data['inventory']:
        require([hand, reserved] == ledger[w, v], f'Inventory reconciliation {w}/{v}')
    require(sum(map(len, data.values())) + sum(master_counts.values()) == 100000 * factor,
            'Combined row count mismatch')


def export(data, folder):
    """Stage every output before publishing; never overwrite a CSV."""
    for name in COLUMNS:
        require(not (folder / f'{name}.csv').exists(), f'Output already exists: {name}.csv')
    with TemporaryDirectory(prefix='.historical_', dir=folder) as staging:
        for name, rows in data.items():
            columns = COLUMNS[name].split()
            money_indexes = {columns.index(c) for c in MONEY_COLUMNS.get(name, [])}
            with (Path(staging) / f'{name}.csv').open('w', encoding='utf-8', newline='') as f:
                writer = csv.writer(f, lineterminator='\n')
                writer.writerow(columns)
                for row in rows:
                    writer.writerow([money(v) if i in money_indexes else
                                     '\\N' if v is None else v for i, v in enumerate(row)])
        created = []
        try:
            for name in COLUMNS:
                dest = folder / f'{name}.csv'
                # Exclusive creation prevents accidental overwrite on Windows.
                with dest.open('xb') as out:
                    created.append(dest)
                    with (Path(staging) / dest.name).open('rb') as source:
                        while chunk := source.read(1024 * 1024):
                            out.write(chunk)
        except BaseException:
            for path in created:
                path.unlink(missing_ok=True)
            raise


# Full profile: stream CSV rows and retain only stock, recent events and
# compact scheduling arrays. All amounts stay in paise until serialization.
FULL_MASTER = dict(zip(MASTER_COUNTS, [100000,150000,50,100,5000,10000,500,10,15000]))
FULL_TARGET = dict(zip(COLUMNS, [500000,1500000,500000,450000,50000,100000,2000000,20000,100000]))
FULL_EVENTS = dict(OPENING_STOCK=100000, PURCHASE_RECEIPT=100000,
                   RESERVE=330000, CANCEL_RELEASE=75000,
                   DISPATCH=1350000, RETURN_RESTOCK=45000)


def full_stream(master, seed, writers):
    import heapq
    import random
    from itertools import count
    rng = random.Random(seed)
    counts, kinds = Counter(), Counter()
    pick = rng.choice
    def write(table, *values):
        writers[table].writerow(values)
        counts[table] += 1

    customers = list(map(int, master['customers'].customer_id))
    warehouses = list(map(int, master['warehouses'].warehouse_id))
    prices = {int(r.variant_id): cents(r.selling_price)
              for r in master['product_variants'].itertuples(index=False)}
    require(len(set(customers)) == 100000 and len(set(warehouses)) == 10
            and len(prices) == 10000 and min(prices.values()) > 0, 'Invalid master keys or prices')
    require((pd.to_datetime(master['customers'].created_at) <= START).all(), 'Master date after START')
    addresses = defaultdict(list)
    for r in master['customer_addresses'].itertuples(index=False):
        addresses[int(r.customer_id)].append(int(r.address_id))
    require(all(addresses[c] for c in customers), 'Missing address')
    loyal = rng.sample(customers, 20000)
    variants = list(prices)
    rng.shuffle(variants)
    hot, normal = variants[:2000], variants[2000:]
    hot_set = set(hot)
    # 20% of SKUs get about 80% of line selections.
    stock, events = {}, []
    sequence = count()
    def schedule(at, w, v, kind, qty, reserved, ref, key):
        require(START <= at < END, 'Inventory date outside 2024-25')
        heapq.heappush(events, (at, next(sequence), w, v, kind, qty, reserved, ref, key))

    def flush(until):
        while events and events[0][0] <= until:
            at, _, w, v, kind, qty, reserved, ref, key = heapq.heappop(events)
            state = stock[w, v]
            state[0] += qty
            state[1] += reserved
            state[3] = at
            if not state[0] >= state[1] >= 0:
                raise ValueError(f'Stock error {at}, warehouse {w}, variant {v}')
            kinds[kind] += 1
            write('inventory_movements', counts['inventory_movements']+1, w, v,
                  kind, qty, reserved, ref, key, at)

    for w in warehouses:
        for v in variants:
            units = rng.randint(170, 210) if v in hot_set else rng.randint(30, 55)
            stock[w,v] = [units, 0, rng.randint(8,15), START]
            write('inventory_movements', counts['inventory_movements']+1, w, v,
                  'OPENING_STOCK', units, 0, r'\N', r'\N', START)
            kinds['OPENING_STOCK'] += 1

    supply = defaultdict(list)
    for r in master['supplier_products'].itertuples(index=False):
        supply[int(r.supplier_id)].append((int(r.variant_id), cents(r.supply_price),
                                          int(r.lead_time_days), int(r.minimum_order_quantity)))
    suppliers = [s for s in supply if len(supply[s]) >= 5]
    require(bool(suppliers), 'Supplier mappings missing')
    # Group procurement by order day, scheduling actual receipt after lead time.
    po_days = Counter(rng.randrange((END-START).days-16) for _ in range(20000))
    def purchase(day):
        for _ in range(po_days[(day-START).days]):
            po = counts['purchase_orders']+1
            supplier, w = pick(suppliers), pick(warehouses)
            items = rng.sample(supply[supplier], 5)
            when = day + timedelta(hours=8)
            receipt = when + timedelta(days=max(i[2] for i in items), hours=1)
            total = 0
            for v, cost, lead, moq in items:
                qty = moq * rng.randint(1,3)
                iid = counts['purchase_order_items']+1
                write('purchase_order_items', iid, po, v, qty, qty, money(cost))
                total += qty*cost
                schedule(receipt, w, v, 'PURCHASE_RECEIPT', qty, 0, 'PURCHASE_ORDER_ITEM', iid)
            write('purchase_orders', po, supplier, w, when, receipt.date(), 'RECEIVED', money(total))

    def payment(oid, method, kind, value, status, when):
        require(START <= when < END, 'Invalid payment date')
        pid = counts['payments']+1
        write('payments', pid, oid, f'CI-TXN-{pid:07d}', method, kind, money(value), status, when)

    # 380K immediate fulfilments, 45K delayed deliveries, 25K cancellations.
    # The final open orders consist of 25K shipped, 15K confirmed, 10K pending.
    closed = bytearray([0])*380000 + bytearray([1])*45000 + bytearray([2])*25000
    rng.shuffle(closed)
    failed = set(rng.sample(range(25000), 10000))
    returned = set(rng.sample(range(425000), 50000))
    damaged = set(rng.sample(range(50000), 5000))
    weights = np.array(WEIGHTS*2)
    monthly = np.random.default_rng(seed).multinomial(len(closed), weights/weights.sum())
    delivered_count = cancelled_count = closed_index = 0
    for m, volume in enumerate(monthly):
        start = datetime(2024+m//12, 1+m%12, 1)
        stop = (start.replace(day=28)+timedelta(days=4)).replace(day=1)
        days = (stop-start).days
        # Leave enough time for delivery, return and refund before cutoff.
        booked = Counter(rng.randrange((min(stop, END-timedelta(days=18))-start).days)
                         for _ in range(int(volume)))
        for d in range(days):
            day = start + timedelta(days=d)
            purchase(day)
            window = closed[closed_index:closed_index+booked[d]]
            closed_index += booked[d]
            remaining = (END-day).days
            if remaining in (3,2,1):
                code, size = {3:(3,25000), 2:(4,15000), 1:(5,10000)}[remaining]
                window.extend(bytearray([code])*size)
            times = sorted(rng.randrange(9*3600,18*3600) for _ in window)
            for second, code in zip(times, window):
                when = day + timedelta(seconds=second)
                flush(when)
                status = ('DELIVERED','DELIVERED','CANCELLED','SHIPPED','CONFIRMED','PENDING')[code]
                oid = counts['orders']+1
                customer = pick(loyal if rng.random()<0.5 else customers)
                address, w = pick(addresses[customer]), pick(warehouses)
                method = 'COD' if code == 3 else pick(('UPI','CARD','NET_BANKING'))
                ship = delivery = None
                return_line = -1
                if code in (0,1,3):
                    ship = when + (timedelta(minutes=30) if code==0 else
                                   timedelta(days=1 if code==3 else rng.randint(1,3)))
                    if code in (0,1):
                        delivery = ship + timedelta(days=rng.randint(2,7))
                        if delivered_count in returned:
                            return_line = rng.randrange(3)
                        delivered_count += 1
                    require(when < ship < END and (not delivery or ship < delivery < END), 'Shipment dates')
                    sid = counts['shipments']+1
                    write('shipments', sid, oid, w, f'CI-TRACK-{sid:07d}', 'Synthetic Courier',
                          ship, delivery or r'\N', status)
                chosen = []
                while len(chosen)<3:
                    v = pick(hot if rng.random()<0.8 else normal)
                    if v not in chosen:
                        chosen.append(v)
                total = refund = 0
                for line,v in enumerate(chosen):
                    iid = counts['order_items']+1
                    qty = pick((1,1,1,1,2,2,2,2,3,3))
                    price = prices[v]
                    pct = rng.randint(5,30) if rng.random() < (0.55 if day.month>=10 else 0.35) else 0
                    discount = (price*qty*pct+50)//100
                    net = qty*price-discount
                    total += net
                    write('order_items', iid, oid, v, w, qty, money(price), money(discount))
                    # Fast fulfilment debits stock directly. Delayed orders hold stock.
                    hold = code in (1,2,3,4)
                    if hold:
                        schedule(when,w,v,'RESERVE',0,qty,'ORDER_ITEM',iid)
                    if code==2:
                        schedule(when+timedelta(minutes=30),w,v,'CANCEL_RELEASE',0,-qty,'ORDER_ITEM',iid)
                    elif ship:
                        schedule(ship,w,v,'DISPATCH',-qty,-qty if hold else 0,'ORDER_ITEM',iid)
                    if line == return_line:
                        rid = counts['returns']+1
                        resell = rid-1 not in damaged
                        back = delivery + timedelta(days=rng.randint(1,7),hours=1)
                        refund = net//qty
                        write('returns',rid,iid,1,'SIZE_OR_PREFERENCE' if resell else 'DAMAGED',
                              'RESELLABLE' if resell else 'DAMAGED',money(refund),back,'COMPLETED')
                        if resell:
                            schedule(back,w,v,'RETURN_RESTOCK',1,0,'RETURN',rid)
                write('orders',oid,customer,address,f'CI-REQ-{oid:07d}',when,status,money(total))
                if code in (0,1,4):
                    payment(oid,method,'PAYMENT',total,'SUCCESS',when+timedelta(minutes=5))
                elif code==2:
                    if cancelled_count in failed:
                        payment(oid,method,'PAYMENT',total,'FAILED',when+timedelta(minutes=5))
                    cancelled_count += 1
                if refund:
                    require(0 < refund <= total and delivery < back < END, 'Invalid refund')
                    payment(oid,method,'REFUND',refund,'SUCCESS',back+timedelta(minutes=1))
        flush(stop-timedelta(seconds=1))
        print(f'Batch {start:%Y-%m}: {counts["orders"]:,} cumulative orders', flush=True)
    require(not events and kinds == FULL_EVENTS and counts['inventory_movements']==2000000,
            f'Movement mismatch: {kinds}')
    for (w,v), state in stock.items():
        write('inventory', w,v,*state)
    require(counts == FULL_TARGET, f'Unexpected totals: {counts}')
    return counts


def run_full(folder, seed):
    from contextlib import ExitStack
    import shutil
    master = read_master(folder, FULL_MASTER)
    with TemporaryDirectory(prefix='.full_',dir=folder) as tmp:
        stage = Path(tmp)
        with ExitStack() as stack:
            writers = {}
            for t, columns in COLUMNS.items():
                output = stack.enter_context((stage/f'{t}.csv').open('w',encoding='utf-8',newline=''))
                writers[t] = csv.writer(output,lineterminator='\n')
                writers[t].writerow(columns.split())
            counts = full_stream(master, seed, writers)
        # Publish only after validation. Exclusive creation protects existing files.
        created = []
        try:
            for t in counts:
                dest = folder/f'{t}.csv'
                with (stage/dest.name).open('rb') as source, dest.open('xb') as out:
                    created.append(dest)
                    shutil.copyfileobj(source, out, 1024*1024)
        except BaseException:
            for dest in created:
                dest.unlink(missing_ok=True)
            raise
    for t in COLUMNS:
        print(f'{t}: {counts[t]:,} rows')
    print(f'Historical records: {sum(counts.values()):,}')
    print(f'Master records: {sum(map(len,master.values())):,}')
    print(f'Combined records: {sum(counts.values())+sum(map(len,master.values())):,}')
    print('Internal validation: PASS')
    print(f'Output: {folder}')


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--profile', choices=['validation', 'intermediate', 'full'], default='validation')
    parser.add_argument('--seed', type=int, default=42)
    args = parser.parse_args()
    # Resolve the CommerceIQ project root
    project_root = Path(__file__).resolve().parents[2]

# Use the existing dataset directory
    folder = project_root / "seed_data" / "generated" / args.profile
    for name in COLUMNS:
        require(not (folder / f'{name}.csv').exists(), f'Output already exists: {name}.csv')
    if args.profile == 'full':
        return run_full(folder, args.seed)
    factor = 10 if args.profile == 'intermediate' else 1
    fixed = {'categories', 'brands', 'warehouses'}
    master_counts = {t: n if t in fixed else n * factor for t, n in MASTER_COUNTS.items()}
    targets = {t: n * factor for t, n in TARGET.items()}
    targets['inventory_movements'] += (factor - 1) * sum(MASTER_COUNTS[t] for t in fixed)
    master = read_master(folder, master_counts)
    data = generate(master, args.seed, factor)
    validate(data, master_counts, targets, factor)
    export(data, folder)
    print('\n=== Historical generation report ===')
    for name in COLUMNS:
        print(f'{name}: {len(data[name]):,} rows')
    print(f'Historical records: {sum(map(len, data.values())):,}')
    print(f'Master records: {sum(master_counts.values()):,}')
    print(f'Combined records: {sum(master_counts.values()) + sum(map(len, data.values())):,}')
    print('Internal validation: PASS')
    print(f'Output: {folder}')


if __name__ == '__main__':
    main()

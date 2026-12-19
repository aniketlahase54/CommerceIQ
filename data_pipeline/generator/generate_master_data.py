"""CommerceIQ master CSV generator. No database writes."""
import argparse
from pathlib import Path
from datetime import datetime
import numpy as np
import pandas as pd
from faker import Faker
# ============================================================
# CommerceIQ - Dataset Generation Profiles
# ============================================================

# Column order:
# customers, customer_addresses, categories, brands,
# products, product_variants, suppliers, warehouses,
# supplier_products
PROFILES = {

    # Day 3 - 100K validation dataset
    'validation': (
        2000,
        3000,
        50,
        100,
        100,
        200,
        10,
        10,
        300
    ),

    # Day 4 - 1 Million intermediate dataset
    'intermediate': (
        20000,
        30000,
        50,
        100,
        1000,
        2000,
        100,
        10,
        3000
    ),

    # Day 4 - 5.5 Million full dataset
    'full': (
        100000,
        150000,
        50,
        100,
        5000,
        10000,
        500,
        10,
        15000
    )
}
TABLES = ['customers','customer_addresses','categories','brands','products','product_variants','suppliers','warehouses','supplier_products']
LOCATIONS = [('Pune','Maharashtra','411001'),('Mumbai','Maharashtra','400001'),('Delhi','Delhi','110001'),('Bengaluru','Karnataka','560001'),('Chennai','Tamil Nadu','600001'),('Hyderabad','Telangana','500001'),('Surat','Gujarat','395001'),('Jaipur','Rajasthan','302001'),('Kolkata','West Bengal','700001'),('Nagpur','Maharashtra','440001')]
GROUPS = ['Clothing','Footwear','Kitchen','Home','Fitness','Stationery','Accessories','Personal Care','Travel','Electronics Accessories']
TYPES = ['Essentials','Classic','Premium','Everyday','Specialty']

def generate(profile, seed, start_date):
    """Build parent records first, then dependent records."""
    n,a,c,b,p,v,s,w,m = PROFILES[profile]
    rng = np.random.default_rng(seed)
    fake = Faker('en_IN'); fake.seed_instance(seed)
    stamp = datetime.fromisoformat(start_date).strftime('%Y-%m-%d %H:%M:%S')
    def location(): return LOCATIONS[int(rng.integers(len(LOCATIONS)))]
    def street(): return f'{fake.building_number()} {fake.street_name()}'[:255]
    data = {}
    def frame(name, rows, columns): data[name] = pd.DataFrame(rows, columns=columns.split())
    frame('customers', ((i,fake.name()[:150],f'customer{i}@example.com',None,stamp) for i in range(1,n+1)), 'customer_id full_name email phone created_at')
    def addresses():
        for i in range(1,a+1):
            cid = i if i<=n else i-n
            city,state,pin = location()
            yield i,cid,'HOME' if i<=n else 'WORK',street(),city,state,pin,'India',int(i<=n)
    frame('customer_addresses', addresses(), 'address_id customer_id address_type address_line city state postal_code country is_default')
    names = [f'{g} - {t}' for g in GROUPS for t in TYPES]
    frame('categories', ((i,name,f'{name} catalog',stamp) for i,name in enumerate(names,1)), 'category_id category_name description created_at')
    frame('brands', ((i,f'Commerce Brand {i:03}', 'Synthetic brand',stamp) for i in range(1,b+1)), 'brand_id brand_name description created_at')
    def products():
        for i in range(1,p+1):
            cat=(i-1)%c+1; brand=int(rng.integers(1,b+1))
            yield i,cat,brand,f'{names[cat-1]} Model {i:05}', 'Synthetic catalog product',1,stamp
    frame('products', products(), 'product_id category_id brand_id product_name description is_active created_at')
    def variants():
        for i in range(1,v+1):
            pid=(i-1)%p+1; cost=int(rng.integers(5000,500000)); price=cost*140//100
            yield i,pid,f'CI-{i:07}', 'Standard', 'Black' if i<=p else 'White',cost/100,price/100,1
    frame('product_variants', variants(), 'variant_id product_id sku size color cost_price selling_price is_active')
    def suppliers():
        for i in range(1,s+1):
            city,state,_=location(); yield i,f'Commerce Supplier {i:04}',f'supplier{i}@example.com',None,city,state,stamp
    frame('suppliers', suppliers(), 'supplier_id supplier_name email phone city state created_at')
    frame('warehouses', ((i,f'{city} Distribution Center',street(),city,state,pin,1) for i,(city,state,pin) in enumerate(LOCATIONS[:w],1)), 'warehouse_id warehouse_name address_line city state postal_code is_active')
    def mappings():
        # Each SKU has one supplier; additional SKUs get a second supplier.
        costs=data['product_variants']['cost_price'].tolist()
        for i in range(m):
            vid=i%v+1; sid=((vid-1+i//v)%s)+1
            yield sid,vid,costs[vid-1],int(rng.integers(2,15)),int(rng.choice([5,10,20,50]))
    frame('supplier_products', mappings(), 'supplier_id variant_id supply_price lead_time_days minimum_order_quantity')
    return data

def validate(data, profile):
    """Fail before exporting if counts, keys or business checks fail."""
    def require(ok, message):
        if not ok: raise ValueError(message)
    keys=['customer_id','address_id','category_id','brand_id','product_id','variant_id','supplier_id','warehouse_id',['supplier_id','variant_id']]
    for name,count,key in zip(TABLES,PROFILES[profile],keys):
        df=data[name]; require(len(df)==count,f'{name}: row count'); require(not df.duplicated(key).any(),f'{name}: duplicate PK')
        require(not df[list(key) if isinstance(key,list) else [key]].isna().any().any(),f'{name}: null PK')
    for table,col in [('customers','email'),('categories','category_name'),('brands','brand_name'),('product_variants','sku')]:
        require(data[table][col].str.casefold().is_unique,f'{table}: duplicate {col}')
    for child,col,parent in [('customer_addresses','customer_id','customers'),('products','category_id','categories'),('products','brand_id','brands'),('product_variants','product_id','products'),('supplier_products','supplier_id','suppliers'),('supplier_products','variant_id','product_variants')]:
        require(data[child][col].isin(data[parent][col]).all(),f'{child}: orphan {col}')
    pv=data['product_variants']; sp=data['supplier_products']
    require((pv.cost_price>=0).all() and (pv.selling_price>=pv.cost_price).all(),'Invalid variant price')
    require((sp.supply_price>=0).all() and (sp.lead_time_days>=0).all() and (sp.minimum_order_quantity>0).all(),'Invalid supplier mapping')
    require(data['customer_addresses'].groupby('customer_id').is_default.sum().eq(1).all(),'Default address rule')
    require(set(pv.variant_id)==set(sp.variant_id),'Missing supplier coverage')

def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--profile',choices=PROFILES,default='validation')
    parser.add_argument('--seed',type=int,default=42)
    parser.add_argument('--start-date',default='2024-01-01',help='Master creation date; align transactions to this date')
    args=parser.parse_args()
    # Resolve the CommerceIQ project root
    project_root = Path(__file__).resolve().parents[2]

    # Store generated CSV files in the existing dataset directory
    out = project_root / "seed_data" / "generated" / args.profile
    if out.exists() and any(out.iterdir()): raise SystemExit(f'Output directory not empty: {out}. Move existing files before regenerating.')
    data=generate(args.profile,args.seed,args.start_date); validate(data,args.profile)
    out.mkdir(parents=True,exist_ok=True)
    for name,df in data.items():
        df.to_csv(out/f'{name}.csv',index=False,encoding='utf-8',lineterminator='\n',float_format='%.2f',na_rep='\\N')
        print(f'{name}: {len(df):,} rows')
    print(f'Total: {sum(map(len,data.values())):,} rows; validation passed. Output: {out}')

if __name__=='__main__': main()

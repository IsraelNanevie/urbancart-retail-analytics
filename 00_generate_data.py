import os
import random
import numpy as np
import pandas as pd

# 1. Lock random seeds so your data matches our analysis 100%
np.random.seed(42)
random.seed(42)

n_rows = 5000

# 2. Generate Customer IDs & Messy Demographics
customer_ids = [f"CUST-{random.randint(1000, 2800)}" for _ in range(n_rows)]
genders = np.random.choice(
    ['Male', 'Female', 'M', 'F', 'female', 'MALE', np.nan],
    n_rows,
    p=[0.35, 0.35, 0.08, 0.08, 0.05, 0.05, 0.04]
)
ages = np.random.choice(list(range(18, 75)) + [-5, 150, np.nan], n_rows)

# 3. Build Product Catalog & Messy Currency Strings
categories = {
    'Apparel': [('Denim Jacket', 85), ('Cotton T-Shirt', 25), ('Chino Pants', 60), ('Wool Sweater', 95)],
    'Footwear': [('Running Sneakers', 110), ('Leather Boots', 145), ('Canvas Slip-Ons', 50)],
    'Accessories': [('Leather Belt', 35), ('Aviator Sunglasses', 75), ('Canvas Backpack', 65), ('Smart Watch Band', 30)]
}

cat_list, prod_list, price_list, cost_list = [], [], [], []
for _ in range(n_rows):
    cat = random.choice(list(categories.keys()))
    prod, base_price = random.choice(categories[cat])
    
    # Format price inconsistently as strings with '$' or 'USD'
    price_str = f"${base_price}.00" if random.random() > 0.2 else f"{base_price} USD"
    if random.random() < 0.03:
        price_str = np.nan
        
    cat_list.append(cat.lower() if random.random() < 0.15 else cat)
    prod_list.append(prod)
    price_list.append(price_str)
    cost_list.append(round(base_price * random.uniform(0.45, 0.65), 2))

# 4. Generate Orders, Discounts & Mixed Date Formats
quantities = np.random.choice([1, 2, 3, 4, 5, -1, 0], n_rows, p=[0.45, 0.25, 0.15, 0.08, 0.04, 0.02, 0.01])
discounts = np.random.choice(['0%', '10%', '15%', '20%', '30%', 'None', np.nan], n_rows, p=[0.35, 0.20, 0.15, 0.12, 0.08, 0.05, 0.05])

dates = pd.date_range(start='2024-01-01', end='2025-12-31', periods=n_rows)
formatted_dates = [
    d.strftime('%Y-%m-%d') if i % 3 == 0 else (d.strftime('%m/%d/%Y') if i % 3 == 1 else d.strftime('%d-%b-%Y'))
    for i, d in enumerate(dates)
]

regions = np.random.choice(['North', 'South', 'East', 'West', ' north ', 'SOUTH', np.nan], n_rows, p=[0.22, 0.22, 0.22, 0.22, 0.04, 0.04, 0.04])
payment_methods = np.random.choice(['Credit Card', 'PayPal', 'Apple Pay', 'Debit Card', 'Cash'], n_rows)
subscriptions = np.random.choice(['Yes', 'No', 'Y', 'N', 1, 0], n_rows)
ratings = np.random.choice([1.0, 2.0, 3.0, 4.0, 5.0, np.nan], n_rows, p=[0.08, 0.10, 0.17, 0.35, 0.20, 0.10])
returned = np.random.choice(['No', 'Yes'], n_rows, p=[0.88, 0.12])

# 5. Assemble DataFrame
df = pd.DataFrame({
    'Transaction_ID': [f"TXN-{10000+i}" for i in range(n_rows)],
    'Order_Date': formatted_dates,
    'Customer_ID': customer_ids,
    'Gender': genders,
    'Age': ages,
    'Region': regions,
    'Category': cat_list,
    'Product_Name': prod_list,
    'Unit_Price': price_list,
    'Unit_Cost': cost_list,
    'Quantity': quantities,
    'Discount_Applied': discounts,
    'Payment_Method': payment_methods,
    'Subscription_Status': subscriptions,
    'Review_Rating': ratings,
    'Is_Returned': returned
})

# 6. Inject 120 Duplicate Rows & Shuffle
duplicates = df.sample(120, random_state=42)
df = pd.concat([df, duplicates], ignore_index=True).sample(frac=1, random_state=42).reset_index(drop=True)

# 7. Save directly into the data/ folder
os.makedirs('data', exist_ok=True)
output_path = os.path.join('data', 'urbancart_messy_sales.csv')
df.to_csv(output_path, index=False)

print(f"Success! Generated {output_path} with {df.shape[0]} rows and {df.shape[1]} columns.")

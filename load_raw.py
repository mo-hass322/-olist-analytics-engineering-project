import duckdb 

con = duckdb.connect("dev.duckdb")
con.execute("CREATE SCHEMA IF NOT EXISTS raw;")

files = {
     "olist_customers_dataset": "../data/raw/olist_customers_dataset.csv",
     "olist_geolocation_dataset": "../data/raw/olist_geolocation_dataset.csv",
     "olist_order_items_dataset": "../data/raw/olist_order_items_dataset.csv",
     "olist_order_payments_dataset": "../data/raw/olist_order_payments_dataset.csv",
     "olist_order_reviews_dataset": "../data/raw/olist_order_reviews_dataset.csv",
     "olist_orders_dataset": "../data/raw/olist_orders_dataset.csv",
     "olist_products_dataset": "../data/raw/olist_products_dataset.csv",
     "olist_sellers_dataset": "../data/raw/olist_sellers_dataset.csv",
     "product_category_name_translation": "../data/raw/product_category_name_translation.csv", 
    }     
   

for table_name, path in files.items():
   con.execute(f"""
        CREATE OR REPLACE TABLE raw.{table_name} As
        SELECT * FROM read_csv_auto('{path}'); 
                                               """)

   print(f"loaded raw.{table_name}")
  

   print("\ntables in raw schema:")  
   for row in con.execute("SHOW TABLES FROM raw;").fetchall():
      print("-",row[0])

con.close()
  
 
 
 

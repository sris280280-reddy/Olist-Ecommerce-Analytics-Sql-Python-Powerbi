import pandas as pd
import os
from sqlalchemy import create_engine


#1.Database connection.
engine = create_engine("postgresql+psycopg2://postgres:Srinivas%40123@localhost:5433/Ecommerce_db")


#2.Folder containing csv files.
data_folder = "data"


#3.Read all csv files and load them into postgresql.
for file in os.listdir(data_folder):
    if file.endswith(".csv"):
        df = pd.read_csv(os.path.join(data_folder, file))
        table_name = file.replace(".csv", "")
        print(df.head())
df.to_sql(table_name, engine, if_exists="replace", index=False, chunksize=10000, method="multi")
print(f"{table_name} is successfully ingested")


#4.close database connection
engine.dispose()
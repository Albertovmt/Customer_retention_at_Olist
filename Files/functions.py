import pandas as pd
from pathlib import Path
from IPython.display import display

DATA_DIR = Path(__file__).parent.parent / "Datasets"

def open_csv(*files_name):
    
    df = []
    for name in files_name:
        df.append(pd.read_csv(DATA_DIR / name))
    return df

def duplicated_rows(names,dataframes):
    print('Number of duplicated rows\n')
    for name, df in zip(names,dataframes):
        print(f'{name}: {df.duplicated().sum()}')

def null_values(names,dataframes):

    print('Null values')
    for name,df in zip(names,dataframes):
        nulls = df.isna().sum()

        if nulls.sum() > 0:
            print(f'\n{name}')
            print('='*50)
            print([nulls[nulls > 0]])

def df_shape(names,dataframes):
    print("Dataframe's shape")
    for name, df in zip(names,dataframes):
        print(f'\n{name}:')
        print(f'{df.shape[0]} rows and {df.shape[1]} columns')
        print('='*50)

def first_glace(names,dataframes):
    for name,df in zip(names,dataframes):
        print(f'\n{name}')
        display(df.head())
        print('='*50)

def save_file(dfs,filenames):
    filenames_csv = []
    for file in filenames:
        filenames_csv.append((file + '.csv'))
    for df, filename in zip(dfs,filenames_csv):
        df.to_csv(filename, index=False)
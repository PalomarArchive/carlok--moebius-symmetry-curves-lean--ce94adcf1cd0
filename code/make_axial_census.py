# make_axial_census.py -- regenerates axial_census.csv (n <= 16), the census used as an independent check.
# Each row: a group type with an axis (C, Cv, Ch, S, D, Dd, Dh), rotation order N, degree n, character chi,
# real dimension of the linear system, and the status of random members (irreducibility certificate modulo 1009,
# floating-point computation of the axis-preserving symmetries). Runtime about one minute.
import pandas as pd
exec(open('axial_census.py').read())
rows = census(16)
df = pd.DataFrame(rows); df['got'] = df['got'].astype(str).replace('nan', '')
df.to_csv('axial_census.csv', index=False)
print(df.status.value_counts().to_dict())

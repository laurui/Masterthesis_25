# Master's thesis: Developing a spatially informed matching workflow to link glacier names to unnamed geometries in the Randolph Glacier Inventory through external toponym sources

Repository for the code used in my master's thesis on name-geometry matching, specifically for the Randolph Glacier Inventory (RGI).


## **Table of Contents**
1. [Introduction](#introduction)
2. [Data and Methods](#data-and-methods)
3. [Repository Structure](#repository-structure)
4. [Results](#results)
---

## **Introduction**
This repository contains code and outputs for my master’s thesis (University of Zurich): an automated spatial matching workflow to link unnamed RGI glacier geometries to glacier toponyms from external, openly available datasets (gazetteers & inventories).
This study applies spatial matching techniques based on area- and distance metrics to find source names for unnamed RGI glacier polygons. This workflow can be applied to any glacier point or polygon geometries, whether named or unnamed.

---

## **Data and Methods**
- **Randolph Glacier Inventory (v7)**: 274,531 glacier entries, of which 263,479 (96%) are unnamed.
- **Reference datasets**: 14 polygon datasets and 10 point datasets from openly available sources.
    - The full database is not hosted on GitHub; only the database schema is provided.
    - For access to the complete database, please contact me directly.
- **Processing Steps**:
  1. Preprocessing and filtering datasets for glacier entries.
  2. The database (called glaciers) is structured into three schemas: raw, core, and meta. Each schema serves a distinct role in
     the data workflow, from initial ingestion to harmonised storage and efficient querying. See mscthesis/database/ for downloadable SQL schema.
  3. Quantitative and spatial analyses to extract meaningful insights.
- **Tools Used**:
  - Python libraries: `pandas`, `geopandas`, `spacy`, `matplotlib`, and more.
  - JupyterLab
  - PostgreSQL for database management.

---

## How to run
Create and activate the Conda environment:
```bash
conda env create -f environment.yml
conda activate <environment-name>
```

## **Folder structure**
- `notebooks/` — main analysis notebooks (numbered in recommended run order)
- `results/` — exported results for validation and RGI region application
- `data_work/` — small auxiliary files only and documentation of all data sources

Most reference data is not included on GitHub due to licensing restrictions. All reference data is cited accordingly in my thesis document. The database schema is available for download, for the full database please contact me directly. For testing on a complete national glacier inventory, users may optionally download the Swiss Glacier Inventory 2016 (GLAMOS), which is released under CC BY 4.0 (see `data_work/README_DATA.md`).

---

## **Repository Structure**
```plaintext
mscthesis/
├── README.md                            # Documentation for repository
├── LICENSE
├── .gitignore
├── environment.yml
├── environment_full.yml
├── database/
│   └── glaciers_schema.sql
├── notebooks/
│   ├── 01_test_metrics.ipynb  
│   ├── 02_unittest.ipynb
│   ├── 03_matching_glaciers.ipynb
│   └── 04_histograms_maps.ipynb
├── data_work/
│   ├── README_DATA.md                   # Documentation for data
│   ├── ne_10m_admin_0_countries/
        └── ne_10m_admin_0_countries.shp 
│   ├── sample_named_rgi_ch_30.fgb
│   ├── sample_named_rgi_ch_50.fgb
├── ├── test_glaciers/
│       ├── test_polygon_aut_moll.fgb
│       └── test_polygon_ch_moll.fgb
├── results/
│   ├── validation/
│   └── run_regions/
└── requirements.txt                     # Python dependencies
```

---

## **Results**
Key results of this project include:
- Possibly correct matches of 12,417 new names to unnamed glaciers in the Randolph Glacier Inventory
- Choropleth maps showing glacier name situation before and after match
- A database with combined glacier names from all listed sources
- A matching and validation framework for glacier names in the Randolph Glacier Inventory, adaptable to other features and inventories
- Suggestions for further work, such as data conflation with the World Glacier Inventory and OpenStreetMap

---

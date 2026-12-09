# Bash DBMS Project

We built a command-line Database Management System using Bash scripting. It allows users to store and retrieve data from the hard disk by simulating database operations using directories and text files. 

## Scope
The application is a CLI menu-based system. We focused on data integrity by implementing strict validation for datatypes, primary keys, and file structure.

## Operations We Permit

We support the following core operations:

| Operation | What It Does | Main Command Used |
| :--- | :--- | :--- |
| **Create Database** | Creates a new folder with `metadata/` and `tables/` subfolders. | `mkdir -p` |
| **List Databases** | Shows all existing database folders. | `ls` |
| **Connect to Database** | Enters the database menu to manage its tables. | `cd` |
| **Drop Database** | Deletes the database folder and all its contents. | `rm -r` |
| **Create Table** | Defines columns, datatypes, and selects a Primary Key. | `touch` |
| **List Tables** | Shows all tables in the connected database. | `ls` |
| **Drop Table** | Deletes a table's data and metadata files. | `rm` |
| **Insert Data** | Adds a new row, validating datatypes and PKs. | `echo >>` (append) |
| **Select Data** | Displays rows in a table with `WHERE`. | `cut`, `printf` |
| **Update Data** | Modifies specific rows with `WHERE`. | `awk -i inplace` |
| **Delete Data** | Removes specific rows based on `WHERE`. | `awk` |

---

## The WHERE Clause Syntax

When using `Select`, `Update`, or `Delete`, we allow an optional `WHERE` clause to filter rows.

The syntax is: `column_name operator value`

*   **column_name:** The exact name of the column.
*   **operator:** One of the supported operators.
*   **value:** The value to compare against.

### Supported Operators
We permit the following operators: `=`, `>`, `<`, `>=`, `<=`.

### How the WHERE Logic Works
We permit `>` and `<` on text columns (e.g., `name > M`), which performs a lexicographical comparison. To make sure numbers and decimals are compared mathematically, we check the column's datatype.

```mermaid
flowchart TD
    A[User enters WHERE condition] --> B[Parse input into Column, Operator, Value]
    B --> C[Retrieve Column Datatype]
    C --> D{Is the column numeric?}
    D -- Yes --> E[Convert Value to Numeric]
    E --> F[Perform Numeric Comparison]
    D -- No --> H[Convert Value to String]
    H --> I[Perform Lexicographical Comparison]
    F --> K[Return Comparison Result]
    I --> K
```

---

## Flow of Operations

### 1. Create Table Flow
We first ask for the table name. Then we loop to ask for column names and datatypes. When the user presses Enter, we ask them to select the Primary Key from the list of columns they just created.

```mermaid
flowchart TD
    A[Prompt Table Name] --> B{Name Valid?}
    B -- No --> A
    B -- Yes --> C[Prompt Column Name]
    C --> D{User pressed Enter?}
    D -- Yes --> E[Prompt to choose Primary Key]
    D -- No --> F[Prompt for Datatype]
    F --> G[Save to Metadata]
    G --> C
    E --> H[Create empty Data File]
```

### 2. Insert Data Flow
We read the metadata file to know the columns. We loop through each column and ask for a value. We validate the datatype and ensure the Primary Key is not empty or duplicated.

```mermaid
flowchart TD
    A[Select Table] --> B[Read Columns from Metadata]
    B --> C[Prompt for Column Value]
    C --> D{Is Primary Key?}
    D -- Yes --> E{Empty or Duplicate?}
    E -- Yes --> C
    E -- No --> F[Append Row to Data File]
    D -- No --> G{Datatype Valid?}
    G -- No --> C
    G -- Yes --> F
```

### 3. Update Data Flow
We start by asking which columns to `SET`. We use a numbered menu for this. After the user picks columns and new values, we ask for an optional `WHERE` condition to filter which rows to update. Finally, we use `awk` to rewrite the file.

```mermaid
flowchart TD
    A[Select Table] --> B[Menu: Choose Columns to SET]
    B --> C{User pressed -1?}
    C -- No --> D[Enter new value & Validate]
    D --> B
    C -- Yes --> E[Prompt for WHERE condition]
    E --> F{WHERE provided?}
    F -- Yes --> G[Find Column Index]
    F -- No --> H[Update ALL rows]
    G --> I[Scan rows & apply logic]
    H --> I
    I --> J[Rewrite Data File using awk]
```

### 4. Select Data Flow
We read the table and headers, ask for an optional `WHERE` condition, and print the results. We wrote a helper function that handles both integer/decimal math and string lexicographical comparisons correctly.

```mermaid
flowchart TD
    A[Select Table] --> B[Read Headers]
    B --> C[Prompt for WHERE condition]
    C --> D[Read Data File Line by Line]
    D --> E{Matches WHERE?}
    E -- Yes --> F[Store Row in Array]
    E -- No --> G[Skip Row]
    F --> H[Print Table]
```

---

## Project Structure
*   `main.sh`: The entry point that loads utilities and runs the main menu.
*   `databases/`: The root folder where data is saved.
    *   `<db_name>/metadata/`: Stores the table definitions and primary key.
    *   `<db_name>/tables/`: Stores the actual data rows.
*   `logic/`: Contains scripts for database and table operations.
*   `utils/`: Contains helper functions for printing tables, validation, and error handling.

## How to Run
1. Open the terminal and navigate to the project directory.
2. Execute the main script:
```bash
./main.sh
```
3. Use the numbered menus to create a database, connect to it, and perform operations.

## Rules We Enforce
*   Database, table, and column names cannot contain spaces.
*   A Primary Key can never be empty or `NULL`.
*   Updating a Primary Key requires a `WHERE` condition to prevent duplicates.
*   Data is stored in a colon-separated format (e.g., `1:Mayar:3.5`).

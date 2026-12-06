#!/bin/bash

# args: database name
function insert_into_table()
{
    db_name=$1
    echo "<o>-----------( Insert Into Table )-----------<o>"

    # building a list of tables names to make user choose from
    table_list=""
    for file in $SCRIPT_DIR/databases/$db_name/metadata/*.txt
    do 
        if [ -f "$file" ]
        then
            table_name=$(basename "$file" .txt)
            table_list="$table_list $table_name" 
        fi
    done

    # if not tables exist return
    if [ -z "$table_list" ]
    then
        echo "No table exist in this database."
        read -p "Press Enter to return."
        return 
    fi

    echo "Choose a table:"
    PS3="Enter table number: "

    select table_name in $table_list
    do
        if [ -n "$table_name" ]
        then
            break
        else
            echo "Invalid choice. Try again."
        fi
    done

    # check if the table exists
    if [ ! -f "$SCRIPT_DIR/databases/$db_name/metadata/$table_name.txt" ]
    then
        echo "Table $table_name does not exist."
        read -p "Press Enter to return."
        return
    fi

    data_row=""
    primary_key_name=""
    primary_key_value=""
    col_num=1

    # find the primary key from the metadata file
    primary_key_line=$(grep "PRIMARY_KEY" "$SCRIPT_DIR/databases/$db_name/metadata/$table_name.txt")
    primary_key_name=$(echo "$primary_key_line" | cut -d: -f2)

    # find the column index of the primary key
    # we need this to check the data file later
    col_index=1
    for line in $(cat "$SCRIPT_DIR/databases/$db_name/metadata/$table_name.txt")
    do
        c_name=$(echo "$line" | cut -d: -f1)
        if [ "$c_name" == "$primary_key_name" ]
        then
            break
        fi
        col_index=$((col_index+1))
    done

    # looping on the metadata file 
    for line in $(cat "$SCRIPT_DIR/databases/$db_name/metadata/$table_name.txt")
    do
        # skip primary key line
        if [[ "$line" == PRIMARY_KEY* ]]
        then
            continue
        fi

        # extract column name and type
        col_name=$(echo "$line" | cut -d: -f1)
        col_type=$(echo "$line" | cut -d: -f2)

        # check if this column is the primary key
        is_pk=0
        if [ "$col_name" == "$primary_key_name" ]
        then
            is_pk=1
        fi

        # prompting the user for the value
        valid_value=0
        while [ $valid_value -eq 0 ]
        do
            read -p "Enter value for $col_name ($col_type) or press Enter to skip: " value
            
            if [ -z "$value" ]
            then
                if [ $is_pk -eq 1 ]  
                then
                    echo "Primary key $col_name cannot be empty."
                    continue
                else
                    value="NULL"
                    valid_value=1
                fi
            else
                # validate the entered value
                validate_input "$value" "$col_type"
                if [ $? -ne 0 ]
                then
                    echo "Invalid input for datatype $col_type."
                    continue
                fi

                # check if the primary key is duplicate
                if [ $is_pk -eq 1 ]
                then
                    check_duplicate_pk "$SCRIPT_DIR/databases/$db_name/tables/$table_name.txt" "$col_index" "$value" 
                    if [ $? -eq 0 ]
                    then
                        echo "Primary key $value already exists. Try again."
                        continue
                    fi
                fi
                valid_value=1
            fi
        done

        # building the row
        if [ -z "$data_row" ]
        then
            data_row="$value"
        else
            data_row="$data_row:$value"
        fi

        col_num=$((col_num+1))
    done

    # saving the row
    echo "$data_row" >> "$SCRIPT_DIR/databases/$db_name/tables/$table_name.txt" 

    echo ""
    echo "Row inserted into $table_name."
    read -p "Press Enter to return to the menu."

}
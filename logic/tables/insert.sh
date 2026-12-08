#!/bin/bash


function insert_into_table()
{
    echo "<o>-----------( Insert Into Table )-----------<o>"

    # it will set the selected_table, primary_key_name, pk_index
    get_table_info

    # if the return of the get_table_info func is 1 (no table exist) then exist
    if [ $? -ne 0 ]
    then
        read -p "Press Enter to return."
        return
    fi

    data_row=""
    col_num=1

    # looping on the metadata file 
    for line in $(cat metadata/$selected_table.txt)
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
            
            # PK: block empty and NULL
            if [ $is_pk -eq 1 ]  
            then
                if [ -z "$value" ] || [ "$value" == NULL ]
                then
                    echo "Primary key $col_name cannot be empty or NULL."
                    continue
                fi
            fi

            # non pk empty then put its value to null
            if [ $is_pk -eq 0 ] && [ -z "$value" ]
            then
                value="NULL"
            fi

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
                check_duplicate_pk tables/$selected_table.txt "$pk_index" "$value" 
                if [ $? -eq 0 ]
                then
                    echo "Primary key $value already exists. Try again."
                    continue
                fi
            fi
            valid_value=1  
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
    echo "$data_row" >> tables/$selected_table.txt

    echo ""
    echo "Row inserted into $selected_table."
    read -p "Press Enter to return to the menu."

}
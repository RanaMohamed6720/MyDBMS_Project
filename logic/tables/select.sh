#!/bin/bash

function select_from_table
{
    clear
    echo "<o>-----------( Select From Table )-----------<o>"

    # select the table
    get_table_info

    if [ $? -ne 0 ]
    then
        # if the user cancelled or no tables exist
        read -p "Press Enter to return."
        return
    fi

    # read column names into the headers array
    # we need the column names to print the table header
    table_headers=()
    typeset -i index=0

    # loop through the metadata file line by line
    for line in $(cat metadata/$selected_table.txt)
    do
        if [[ "$line" == PRIMARY_KEY* ]]
        then
            continue
        fi
        c_name=$(echo "$line" | cut -d: -f1)

        # store the column name in the array
        table_headers[$index]="$c_name"
        index=$((index+1))
    done


    # ask for where condition
    col_names=("${table_headers[@]}") 
    get_where_condition
    
    if [ $? -ne 0 ]
    then
        read -p "Press Enter to return."
        return
    fi

    # read matching data rows and storing them in array
    table_rows=()
    typeset -i row_index=0
    data_file=tables/$selected_table.txt

    if [ -f "$data_file" ]
    then
        # reading data line by line
        while read -r data_line
        do
            if [ -z "$where_condition" ]
            then
                # no where
                table_rows[$row_index]="$data_line"
                row_index=$((row_index+1))
            else
                # if there is a where, we extract the value from the specific column we are filtering on
                row_val=$(echo "$data_line" | cut -d: -f"$where_col_index")

                # check if the value matches the condition
                row_matches_where "$row_val"
                if [ $? -eq 0 ]
                then
                    table_rows[$row_index]="$data_line"
                    row_index=$((row_index+1))
                fi
            fi
        done < $data_file
    fi

    # check if any rows matched the condition
    if [ $row_index -eq 0 ]
    then
        echo ""
        echo "No rows found."
        read -p "Press Enter to return."
        return
    fi

    # print the table
    echo ""
    print_table

    echo ""
    echo "Total rows: $row_index"
    read -p "Press Enter to return."
}
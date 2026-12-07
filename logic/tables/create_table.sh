#!/bin/bash

# args: database name
function create_table()
{
    db_name=$1
    print_menu "table_creation"

    valid_table=0

    while [ $valid_table -eq 0 ]
    do
        read -p "Enter the table name (or press Enter to finish): " table_name

        # if the user presses enter without typing a name, exit the function
        if [ -z "$table_name" ]
        then
            # return to tell create_db that we are done adding tables
            return 1
        fi

        case "$table_name" in
            *" "*)
                echo "Table name cannot contain spaces."
                continue
                ;;
        esac

        if [ -f "$SCRIPT_DIR/databases/$db_name/metadata/$table_name.txt" ]
        then
            echo "Table $table_name already exists."
            continue
        fi

        valid_table=1

    done

    col_num=1
    columns_list=""

    while true
    do
        echo ""
        read -p "Enter column name number $col_num (or press Enter to finish): " col_name

        # if the user presses enter without typing anything, finish the columns
        if [ -z "$col_name" ] 
        then
            break
        fi

        # check if column name contains spaces 
        if [[ "$col_name" == *" "* ]]
        then
            echo "Column name cannot contain spaces."
            continue
        fi

        # check if column name already exists
        # we add commas around the list to ensure exact matches
        if [[ ",$columns_list," == *",$col_name,"* ]]
        then
            echo "Column $col_name already exists in this table."
            continue
        fi

        # show the datatype menu for this column
        print_menu "datatypes"
        
        valid_type=0
        
        while [ $valid_type -eq 0 ]
        do
            read -p "Select datatype (1-3): " type_choice

            case $type_choice in
                1)
                    col_type="integer"
                    valid_type=1
                    ;;
                
                2) 
                    col_type="text"
                    read -p "Enter maximum length for text: " col_length
                    col_type="text($col_length)"
                    valid_type=1
                    ;;

                3)
                    col_type="decimal"
                    valid_type=1
                    ;;

                *)
                    echo "Invalid choice. Please select 1, 2, or 3."
                    ;;
                esac
        done

        echo "$col_name:$col_type" >> "$SCRIPT_DIR/databases/$db_name/metadata/$table_name.txt"

        if [ -z "$columns_list" ]
        then
            columns_list="$col_name"
        else
            columns_list="$columns_list,$col_name"
        fi

        echo "Column $col_name is added"
        col_num=$((col_num+1))

    done

    # if the user pressed enter and didn't add cols, cancel the creation
    if [ -z "$columns_list" ]
    then
        echo "No columns defined. Table creation cancelled."
        rm -f "$SCRIPT_DIR/databases/$db_name/metadata/$table_name.txt"
        read -p "Press enter to return."
        return 1
    fi


    valid_pk=0
    while [ $valid_pk -eq 0 ]
    do
        echo ""
        echo "Available columns: $columns_list"
        read -p "Choose the primary key from the above: " primary_key

        # check if the chosen key is inside the column list
        if [[ ",$columns_list," == *",$primary_key,"* ]]
        then
            valid_pk=1
        else
            echo "$primary_key is not one of the defined columns. Try again."
        fi
    done

    # save the primary key and create empty data file
    echo "PRIMARY_KEY:$primary_key" >> "$SCRIPT_DIR/databases/$db_name/metadata/$table_name.txt"

    touch "$SCRIPT_DIR/databases/$db_name/tables/$table_name.txt" 

    echo "Table $table_name is created successfully."
    read -p "Press Enter to return to the menu."

    return 0
}
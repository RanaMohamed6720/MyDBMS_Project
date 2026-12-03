#!/bin/bash

function create_database()
{
    print_menu create_db

    valid_name=0

    while [ $valid_name -eq 0 ]
    do
        read -p "Enter the new database name: " db_name

        # check if empty
        if [ -z "$db_name" ]
        then
            echo "Database name cannot be empty."
            continue
        fi

        # check if have spaces
        case "$db_name" in 
            *" "*) 
                echo "Database name cannot contain spaces."
                continue
                ;;
        esac

        # check if already exists
        if [ -d databases/$db_name ]
        then
            echo "Database $db_name already exists."
            continue
        fi

        valid_name=1
    done

    mkdir -p databases/$db_name/tables
    mkdir -p databases/$db_name/metadata

    echo ""
    echo "Database $db_name is created successfully."
    read -p "Press Enter to return to the main menu."
}

#!/bin/bash

function print_menu()
{
    menu_type=$1
	
    clear

    case $menu_type in
        "main")
	    echo "<o>-----------( Main Menu )-----------<o>"
            echo "Select an option from the menu below:"
            echo "1) Create Database"
            echo "2) List Databases"
            echo "3) Connect to Database"
	    echo "4) Drop Database"
            echo "<o>------------------------------------<o>"
        ;;

	"db_operations")
            echo "<o>-----------( Connected to $2 Database )-----------<o>"
            echo "Select a database operation:"
	    echo "1) Create Table"
            echo "2) List Tables"
            echo "3) Drop Table"
            echo "4) Insert Into Table"
            echo "5) Select From Table"
            echo "6) Delete From Table"
            echo "7) Update Table"
            echo "<o>------------------------------------<o>"

        ;;

	"table_creation")
	    echo "<o>-----------( Create New Table )-----------<o>"
	    echo "Follow the prompts to define your table."
	    echo "Press Enter as the column name to finish."
	    echo "<o>------------------------------------------<o>" 
	;;

	"datatypes")
	    echo "<o>-----------( Data Types )-----------<o>"
	    echo "Choose the datatype for this column:"
	    echo "1) Integer"
        echo "2) Text"
        echo "3) Decimal"
	    echo "<o>------------------------------------<o>"
	;;

	"create_db")
		echo "<o>-----------( Create New Database )-----------<o>"
		echo ""
		;;

	*)
	    echo "Unknown menu type $menu_type"
	    ;;
    esac
}

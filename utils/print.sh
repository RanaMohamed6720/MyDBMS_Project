#!/bin/bash

function print_menu()
{
    menu_type=$1
	
    clear

    case $menu_type in
        "main")
        ;;

	"db_operations")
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

	create_db")
		echo "<o>-----------( Create New Database )-----------<o>"
		echo ""
		;;

	*)
	    echo "Unknown menu type $menu_type"
	    ;;
    esac
}

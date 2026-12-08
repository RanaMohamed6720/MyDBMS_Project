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

# usage: print_table headers_array_name rows_array_name
function print_table
{
	typeset -i num_cols=${#table_headers[@]}
	typeset -i i=0
	typeset -i j=0

	# calculate width for each column starting with the width of each header
	widths=()
	i=0
	while [ $i -lt $num_cols ]
	do
		widths[$i]=${#table_headers[$i]}
		i=$((i+1))
	done

	# check every row if a value is wider than the header
	# expand the column width to fit it
	for row in "${table_rows[@]}"
	do
		j=0
		while [ $j -lt $num_cols ]
		do
			# extract the jth field 
			field=$(echo "$row" | cut -d: -f$((j+1)))
			if [ -n "$field" ]
			then
				len=${#field}
				# if the field is longer than the current width, update width
				if [ $len -gt ${widths[$j]} ]
				then
					widths[$j]=$len
				fi
			fi
			j=$((j+1))
		done
	done

	# top border
	border="┌"
	i=0
	while [ $i -lt $num_cols ]
	do
		# +2 for padding one space on each side
		typeset -i w=$(( ${widths[$i]} + 2 ))
		typeset -i k=0
		while [ $k -lt $w ]
		do
			border="$border─"
			k=$((k+1))
		done
		# add ┬ between columns and not after the last one
		if [ $i -lt $((num_cols - 1)) ]
		then
			border="$border┬"
		fi
		i=$((i+1))
	done
	border="$border┐"
	echo "$border"

	# print header row 
	# pattern | head1 | head2 | 
	header_line="|"
	i=0
	while [ $i -lt $num_cols ]
	do
		# pad the header value to the col width
		padded=$(printf " %-*s " ${widths[$i]} "${table_headers[$i]}")
		header_line="$header_line$padded|"
		i=$((i+1)) 
	done
	echo "$header_line"

	# print the header separator
	sep="├"
	i=0
	while [ $i -lt $num_cols ]
	do
		typeset -i w=$(( ${widths[$i]} + 2 ))
		typeset -i k=0

		while [ $k -lt $w ]
		do
			sep="$sep─"
			k=$((k+1))
		done
		if [ $i -lt $((num_cols - 1)) ]
		then
			sep="$sep┼"
		fi
		i=$((i+1))
	done
	sep="$sep┤"
	echo "$sep"

	# print data rows
	for row in "${table_rows[@]}"
	do
		row_line="│"
		j=0
		while [ $j -lt $num_cols ]
		do
			field=$(echo "$row" | cut -d: -f$((j+1)))
			val="$field"

			# pad the value to the col width
			padded=$(printf " %-*s " ${widths[$j]} "$val")
			row_line="$row_line$padded│"
			j=$((j+1))
		done
		echo "$row_line"
	done

	# print the bottom border
	border="└"
	i=0
	while [ $i -lt $num_cols ]
	do
		typeset -i w=$(( ${widths[$i]} + 2 ))
		typeset -i k=0
		while [ $k -lt $w ]
		do
			border="$border─"
			k=$((k+1))
		done
		if [ $i -lt $((num_cols-1)) ]
		then
			border="$border┴"
		fi
		i=$((i+1))
	done
	border="$border┘"
	echo "$border"
}
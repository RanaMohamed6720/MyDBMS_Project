#!/bin/bash

function delete_from_table
{
	echo ""
	echo "<o>-----------( Delete From Table )-----------<o>"
	
	get_table_info
	
	if [ $? -eq 1 ]
	then
		read -p "Press Enter to return.."
		return
	fi

	echo ""	
	echo "<o>-----------( Deleting From $selected_table )-----------<o>"
	echo "" 
	
	# Get columns name to echo to user
	get_column_names $selected_table
	
	echo "Column Names: ($col_names_str)"
	echo "" 
	while true
	do
		parse_where_condition
	
		# If check if user discarded where condition
		if [ $? -eq 1 ]
		then
			echo "WARNING! Discarding WHERE clause will delete all rows in table $selected_table"
		
			while true
			do
				read -p "Do you want to continue? [y/n]: " choice
		
				case $choice in
					[Yy]|[Yy][Ee][Ss])

						# Empty the table file
						> tables/${selected_table}.txt
	
						echo "Deleted all rows in table $selected_table."
						read -p "Press Enter to continue.."
						break 2
                        		;;
                        		[Nn]|[Nn][Oo])
	
                                		echo "Delete operation cancelled."
						return 1
                        		;;
                        		*)
                                		echo "Invalid Option. Try again.."
                                		continue
                        		;;
				esac
			done
		else
		
			# put column names in a global variable col_names (will be accessed by get_column_index function)

			col_names=($( head -n -1 metadata/${selected_table}.txt | awk -F: '{print $1}'))
		
			# $field_name : global variable from parse_where_condition function
			# get_column_index : function from db_helpers.sh to get column index

			get_column_index $field_name	
		
			if [ $? -eq 1 ]
			then 
				echo "Column name '$field_name' doesn't exist" 
				echo $field_name
				read -p "Press Enter to try again (-1 to return): " choice
				
				if [ "$choice" = "-1" ]
				then
					return 1	
				fi
			else
				
				# 1. validate input datatype
				# $col_index is a global variable
				# get datatype of the corresponding column

				metadata_line=$( sed -n "${col_index}p" "metadata/${selected_table}.txt" )						
				datatype=$(echo $metadata_line | awk -F: '{ print $2 }' )
					
				
				# validate that input matches the datatype
				validate_input $value $datatype
				
				if [ $? -eq 1 ]
				then
					echo "Value doesn't match the datatype of the column."
					read -p "Press Enter to try again (-1 to return): " choice

                                	if [ "$choice" = "-1" ]
                                	then
                                        	return 1
                                	else
						continue
					fi

				fi

				# 2. If valid input, delete from file
				
				awk -v val="$value" -v op="$operator" -v col="$col_index" -v dtype="$datatype" \
				'BEGIN { FS=":" }
				 {
				    is_match = 0
				    if (dtype == "integer" || dtype == "decimal") {
				        if (op == "=")  { if ($col + 0 == val + 0) is_match = 1 }
					if (op == ">")  { if ($col + 0 > val + 0)  is_match = 1 }
					if (op == "<")  { if ($col + 0 < val + 0)  is_match = 1 }
					if (op == ">=") { if ($col + 0 >= val + 0) is_match = 1 }
					if (op == "<=") { if ($col + 0 <= val + 0) is_match = 1 }
				    }
				    else {
					if (op == "=")  { if ($col == val) is_match = 1 }
					if (op == ">")  { if ($col > val)  is_match = 1 }
					if (op == "<")  { if ($col < val)  is_match = 1 }
					if (op == ">=") { if ($col >= val) is_match = 1 }
					if (op == "<=") { if ($col <= val) is_match = 1 }
				    }
				    if( is_match == 0){
					print $0
				    }
				}' "tables/${selected_table}.txt" > temp.txt
				
				mv temp.txt tables/${selected_table}.txt
				
				echo "Delete operation done successfully"			
				read -p "Press Enter to return.."
				return 0
			fi
		fi
	done	
	
}

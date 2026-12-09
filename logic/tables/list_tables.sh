#!/bin/bash

function list_tables
{
        tables=($(ls tables))
        # if list is empty, return 1
        if [ ${#tables[*]} -eq 0 ]
        then	
		echo "No tables exist for this database."
        else
	        typeset -i i=0
        	typeset -i table_num
		
		echo ""
        	echo "<o>-----------( Table Names )-----------<o>"

        	while [ $i -lt ${#tables[*]} ]
        	do
			
			# extract table names without .txt prefix
                	table_name=$( echo ${tables[$i]} |  sed 's/\.txt$//')
			
			# used helper function in db_helpers.sh to get columns name
			get_column_names $table_name

                	table_num=i+1
			
			echo "$table_num. $table_name ($col_names_str)" 

                	i=i+1
        	done
        fi
}


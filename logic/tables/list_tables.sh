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

        	echo "<o>-----------( Table Names )-----------<o>"

        	while [ $i -lt ${#tables[*]} ]
        	do
			# extract column names from metadata file	
			col_names=$( head -n -1 metadata/${tables[$i]} | awk -F: '{ if(NR > 1) printf ", "; printf "%s", $1;}'  )
			
			# extract table names without .txt prefix
                	table_name=$( echo ${tables[$i]} |  sed 's/\.txt$//')
                	table_num=i+1
			
			echo "$table_num. $table_name ($col_names)" 

                	i=i+1
        	done
        fi
}


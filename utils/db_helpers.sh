#!/bin/bash

# set global variables: selected_table, primary_key_name, pk_index
# returns 0 on success, 1 on failure/cancel

function get_table_info
{
    # building a list of tables names to make user choose from
    table_list=""

    for file in metadata/*.txt
    do
        if [ -f "$file" ]
        then
            # extracting file name from the path 
            filename=$(echo $file | cut -d/ -f2)

            # removing the extension
            t_name=$(echo $filename | sed 's/\.txt$//')
            table_list="$table_list $t_name"
        fi
    done

    if [ -z "$table_list" ]
    then
        echo "No tables exist in this database."
        return 1
    fi

    # let the user choose 
    echo "Choose a table: "
    PS3="Enter table number (or -1 to cancel): "
    select selected_table in $table_list
    do
        # user typed -1 then cancel
        if [ "$REPLY" -eq -1 ]
        then
            return 1
        fi

        if [ -n "$selected_table" ]
        then
            break
        else
            echo "Invalid choice. Try again."
        fi
    done

    # find pk name
    metadata_file=metadata/$selected_table.txt
    primary_key_name=$(grep "PRIMARY_KEY" $metadata_file | cut -d: -f2)

    # find pk column index
    pk_index=1
    for line in $(cat $metadata_file)
    do
        if [[ "$line" == PRIMARY_KEY* ]]
        then
            break
        fi

        c_name=$(echo "$line" | cut -d: -f1)
        if [ "$c_name" == "$primary_key_name" ]
        then
            break
        fi

        pk_index=$((pk_index+1))
    done

    return 0
}

# GLOBAL VARIABLES:
# field_name
# operator
# value

# Return Codes
# 0 : Success
# 1 : User discarded WHERE clause

function parse_where_condition
{
        echo "Enter you WHERE condition in the folowing format:"
	echo -e "\e[1m    +---------------------------+ "
        echo -e "    | column_name operator value | "
	echo -e "    +---------------------------+   \e[0m"
        echo "Supported operators are (=, >, <, >=, <=)"
        echo ""

        # [ ]* matches zero or more spaces
        # (>=|<=|=|>|<) groups the supported operators using OR (|)
        # Bash automatically stores the matched groups in BASH_REMATCH, used () to capture the matches
        # . matches any character except a newline

        regex='^([^ ]+)[ ]*(>=|<=|=|>|<)[ ]*(.+)$'

        while true
        do
                read -p "WHERE (press Enter to discard): " condition

                if [[ -z $condition ]]
                then
                        return 1
                fi


                if [[ $condition =~ $regex ]]
                then
                        field_name=${BASH_REMATCH[1]}
                        operator=${BASH_REMATCH[2]}
                        value=${BASH_REMATCH[3]}
 
                        return 0
                else
                        echo "Invalid WHERE clause, please try again."
                fi
        done
}

# usage: get_column_index col_name
# sets global variables: col_index (1 based)
# returns 0 on success, 1 if column not found

function get_column_index
{
    col_name=$1
    col_index=0
    typeset -i w=0

    while [ $w -lt ${#col_names[@]} ]
    do
        if [ "${col_names[$w]}" == "$col_name" ]
        then
            col_index=$((w + 1))
            return 0
        fi
        w=$((w + 1))
    done
    return 1

}

# Usage: Get column names of a table
# Returns: string of column names, comma separated
# Parameters passed: table_name

function get_column_names
{
	table_name=$1

	# extract column names from metadata file
	col_names_str=$( head -n -1 metadata/${table_name}.txt | awk -F: '{ if(NR > 1) printf ", "; printf "%s", $1;}'  )

}

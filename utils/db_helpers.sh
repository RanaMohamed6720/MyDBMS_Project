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

        regex='^([^ >=<!]+)[ ]*(>=|<=|=|>|<)[ ]*(.+)$'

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

# requires global arrays: col_names, col_types
# sets: set_indeices, set_values, set_count, updating_pk
# returns 0 on success, 1 on cancel

function get_set_clauses
{
    # collect SET clauses using select menu
    set_indices=()
    set_values=()
    set_count=0
    updating_pk=0 

    while true
    do
        echo ""
        echo "Choose a column to SET: "
        PS3="Enter column number (or -1 to finish): "

        select target_col in "${col_names[@]}"
        do
            # if user typed -1, break out of both select and while
            if [ "$REPLY" -eq -1 ]
            then
                break 2
            fi

            # valid col choice
            if [ -n "$target_col" ]
            then
                break
            else
                echo "Invalid choice. Try again."
            fi
        done

        # find the index of the chosen col which is REPLY value -1
        target_index=$((REPLY - 1))

        # prompt for new value and validate
        valid_value=0
        while [ $valid_value -eq 0 ]
        do
            read -p "Enter new value for $target_col (${col_types[$target_index]}): " new_value

            if [ "$target_col" == "$primary_key_name" ]
            then
                if [ -z "$new_value" ] || [ "$new_value" == "NULL" ]
                then
                    echo "Primary key $primary_key_name cannot be empty."
                    continue
                fi
            fi

            validate_input "$new_value" ${col_types[$target_index]}
            if [ $? -eq 0 ]
            then
                valid_value=1
            else
                echo "Invalid input for datatype ${col_types[$target_index]}."
            fi
        done

        # handling duplication column selection, last value wins
        existing_set=0
        typeset -i j=0

        while [ $j -lt $set_count ]
        do
            if [ ${set_indices[$j]} -eq $target_index ]
            then
                set_values[$j]="$new_value"
                existing_set=1
                echo "Column $target_col updated again. Last value will be used."
                break
            fi
            j=$((j + 1))
        done

        if [ $existing_set -eq 0 ]
        then
            set_indices[$set_count]=$target_index
            set_values[$set_count]="$new_value"
            set_count=$((set_count + 1))
            echo "SET $target_col = $new_value"
        fi

        # mark if pk is being updated 
        if [ "$target_col" == "$primary_key_name" ]
        then
            updating_pk=1
        fi

    done

    if [ $set_count -eq 0 ]
    then
        echo "No columns selected for update. Operation cancelled."
        return 1
    fi
    return 0
}

# requires global array: col_names
# sets: where_condition, where_col_index, field_name, operator, value
# returns: 0 on success, 1 on error

function get_where_condition
{
    read -p "Do you want to add a WHERE condition? (y/n): " want_where

    where_condition=""

    if [[ "$want_where" == "y" || "$want_where" == "Y" ]]
    then
        parse_where_condition 

        # if the user pressed enter, treat as no WHERE
        if [ $? -eq 1 ]
        then
            echo "No WHERE condition. Updating ALL rows."
            where_condition=""
        else
            where_condition="$field_name $operator $value"
            echo "WHERE condition: $where_condition" 

            get_column_index $field_name
            if [ $? -ne 0 ]
            then 
                echo "Column $field_name not found in table $selected_table."
                return 1
            fi
            where_col_index=$col_index

            # find the datatype of the WHERE column
            where_col_type=""
            typeset -i t=0
            while [ $t -lt ${#col_names[@]} ]
            do
                if [ "${col_names[$t]}" == "$field_name" ]
                then
                    where_col_type="${col_types[$t]}"
                    break
                fi
                t=$((t+1))
            done
        fi
    fi

    return 0 
}

# requires pk_index, where_col_index, operator, value, updating_pk
# returns 0 if safe, 1 if duplicate found

function will_pk_conflict
{
    data_file=tables/$selected_table.txt

    # duplicate primary key check
    # if the user is updating the primary key col 
    # and provides a where condition
    if [ $updating_pk -ne 1 ] || [ -z "$where_condition" ]
    then
        return 0 # no conflict possible
    fi

    # find which set index has the pk
    pk_set_value=""
    typeset -i kk=0
    while [ $kk -lt $set_count ]
    do
        if [ ${set_indices[$kk]} -eq $((pk_index - 1)) ]
        then
            pk_new_value=${set_values[$kk]}
            break
        fi
        kk=$((kk+1))
    done

    # count how many rows match the WHERE condition
    typeset -i match_count=0

    # scan every row in the data file
    while read -r data_line
    do
        # extract this row current pk
        existing_pk=$(echo "$data_line" | cut -d: -f"$pk_index")

        # extract this row's value for the WHERE column
        row_where_val=$(echo "$data_line" | cut -d: -f"$where_col_index")

        # does this row matches the where condition?
        # if yes, this row will be updated by awk
        # if no, this row will keep its current pk
        row_matches=0
        row_matches_where "$row_where_val"
        if [ $? -eq 0 ]
        then
            row_matches=1
        fi

        # count matching rows
        if [ $row_matches -eq 1 ]
        then
            match_count=$((match_count + 1))
        fi

        if [ $row_matches -eq 0 ] && [ "$existing_pk" == "$pk_new_value" ]
        then
            echo ""
            echo "Cannot set primary key to $pk_new_value."
            echo "That value already exists."
            return 1
        fi

    done < $data_file

    # if more than one row matches the WHERE, assigning the same pk to all is invalid
    if [ $match_count -gt 1 ]
    then
        echo ""
        echo "Cannot set primary key to $pk_new_value."
        echo "The WHERE condition matches $match_count rows, assigning the same PK to multiple rows is invalid."
        return 1
    fi

    return 0
}

# requires: operator, value
# usage: row_matches_where "row_val"
# returns: 0 if match, 1 if no match

function row_matches_where
{
    typeset row_val=$1

    # if the col is numeric we use numeric comparison using awk
    if [ "$where_col_type" == "integer" ] || [ "$where_col_type" == "decimal" ]
    then
        case "$operator" in
            "=")  
                result=$(awk "BEGIN { print ($row_val == $value) }") 
                ;;
            ">")  
                result=$(awk "BEGIN { print ($row_val > $value) }") 
                ;;
            "<")  
                result=$(awk "BEGIN { print ($row_val < $value) }") 
                ;;
            ">=") 
                result=$(awk "BEGIN { print ($row_val >= $value) }") 
                ;;
            "<=") 
                result=$(awk "BEGIN { print ($row_val <= $value) }") 
                ;;
        esac
        
        # awk prints 1 for true, 0 for false
        if [ "$result" -eq 1 ]; then return 0; fi
    else
        # else we use the string comparison
        case "$operator" in
            "=")  
                if [[ "$row_val" == "$value" ]]
                then 
                    return 0
                fi 
                ;;
            ">")  
                if [[ "$row_val" > "$value" ]]
                then 
                    return 0
                fi 
                ;;
            "<")  
                if [[ "$row_val" < "$value" ]]
                then
                    return 0
                fi
                ;;
            ">=") 
                if [[ "$row_val" > "$value" ]] || [[ "$row_val" == "$value" ]]
                then 
                    return 0
                fi 
                ;;
            "<=") 
                if [[ "$row_val" < "$value" ]] || [[ "$row_val" == "$value" ]]
                then 
                    return 0
                fi 
                ;;
        esac       
    fi
    return 1
}
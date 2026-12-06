!/bin/bash

function list_tables
{
        tables=($(ls tables))
        # if list is empty, return 1
        if [ -z $tables ]
        then
                return 1
        fi

        typeset -i i=0
        typeset -i table_num

        echo "<o>-----------( Table Names )-----------<o>"

        while [ $i -lt ${#tables[*]} ]
        do
                table_name=$( echo ${tables[$i]} |  sed 's/\.txt$//')
                table_num=i+1

                echo "#$table_num. $table_name"

                i=i+1
        done
        return 0
}


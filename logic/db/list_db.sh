#!/bin/bash

function list_databases()
{
    clear
    # check if databases folder is empty
    if [ -z "`ls databases`" ]
    then
        echo "No databases found."
    else
        echo "<o>-----------( Existing Databases )-----------<o>"
        echo ""

        typeset -i i=1
        for db in `ls -F databases/ | grep "/" | sed 's/\///'`
        do
            echo "$i. $db"
            i=$((i+1))
        done

        echo ""
        echo "<o>-------------------------------------------<o>"
    fi
}


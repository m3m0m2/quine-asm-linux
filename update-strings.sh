#!/bin/bash
# (c) 2026 m3m0m2 (on github)

src="quine.s"

if [ $# -eq 1 ]
then
    src="$1"
fi

grep -B 10000 '^#EOF$' "$src"

while IFS= read -r line; do
    #esc_line=$(echo "$line" | sed 's/\\/\\\\/g' | sed 's/"/\\"/g')
    #
    # Current limitations:
    #   \ should be escaped as \\ in strings
    #   " should be escaped as \" in strings
    if [[ "$line" = *'\'* ]];then
        echo '\ is not currently supported'
        exit 1
    fi
    if [[ "$line" = *'"'* ]];then
        echo '" is not currently supported'
        exit 1
    fi

    esc_line="$line"
    echo "    .string \"$esc_line\""
    if [[ "$line" = '#EOF' ]]
    then
        break
    fi
done < "$src"

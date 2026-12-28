#!/bin/bash
# usage: draft.sh <outfile> <promptfile>
python3 ~/workspace/custom-skills/magpie_call/scripts/magpie_call.py --stdin --model remote-magpie/ai-studio/gemini-3.8-flash --max-tokens 7000 --timeout 180 --json < "$2" > /tmp/draft.json
python3 -c "
import json,sys
d=json.load(open('/tmp/draft.json'))
open(sys.argv[1],'w').write(d['content'])
print(d['actual_model'], d['usage']['total_tokens'], len(d['content']))
" "$1"

# dumpfeat.jq
#
# Usage: jq -r --arg FEAT "blah" -f ./dumpfeat.jq Features.json
#
# Walks property whose name starts with "blah" in Features.json
# and pretty-prints the constraints

include "libparser";

.parameters[] | select (.name | startswith($FEAT)) | .constraints[] | walknode

# SPDX-License-Identifier: GPL-2.0
#
# Author: Marc Zyngier <maz@kernel.org>
#
# Search for a string in the AARCHMRS pseudocode, and report
# the matching system registers
#
# Usage: jq -r --arg STR "something" -f ./grepreg.jq Registers.json

include "libparser";

def grepaccessors(name):
	.accessors[] |
	accessorencoding as $enc |
	# None of the MSRimmediate accessors have an access
	# array, leading to an exception if we don't use []?.
	# This is also missing in the ARM ARM...
	(.access.access[]? | walkaccessperm(1)) |
	    select(($ARGS.named.STR == null or
	    	    contains("\($ARGS.named.STR)")) and
		   ("\($enc)" | startswith("\($ARGS.named.STR)") | not)) |
	    capture("(?<x>\($ARGS.named.STR)[^)]+)") | "\(name):\t\($enc)\t\(.x)"
	;

.[] | select (._type == "Register" or ._type == "RegisterArray") |
      select (.state == "AArch64" and
	      ($ARGS.named.REG == null or .name == $ARGS.named.REG)) |
	      .name as $n | grepaccessors($n)

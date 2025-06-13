# SPDX-License-Identifier: GPL-2.0
#
# dumpreg.jq: JSON arm64 system register data extractor
#
# Author: Marc Zyngier <maz@kernel.org>
#
# Usage: jq -r --arg REG "XZY_ELx" -f ./dumpreg.jq Registers.json

# Dump a set of semi-pertinent informations (encodings, fields,
# conditions, field position and width) about register XZY_ELx as
# contained in ARM's AARCHMRS_BSD_A_profile JSON tarball.

# Not setting REG will dump the whole register file in one go. While
# this is entertaining, it isn't very useful.

# This can/should be used to populate the arch/arm64/tools/sysreg
# file, instead of copying things by hand.

# The tool currently has a bunch of limitations that users need to be
# aware of, but none that should have a major impact on the usability:

# - All accessors are shown, irrespective of the conditions in which
#   the accessors are actually available

# - All Fields.ConstantField are displayed as UnsignedEnum,
#   irrespective of the signess of the field (as the JSON doesn't
#   carry this information).

# - Value ranges are displayed using '[...]'.

# - Fields are processed and displayed in the order of the JSON
#   source, which may not be the order in the register.

# - Conditional fields may appear multiple times.

# - ... and probably more...

include "libparser";

def accessors:
	.accessors[] |
	accessorencoding,
	if ($ARGS.named.WITHACC) then
		# None of the MSRimmediate accessors have an access
		# array, leading to an exception if we don't use []?.
		# This is also missing in the ARM ARM...
		(.access.access[]? | walkaccessperm(1))
	else
		empty
	end;

def regcondition:
	if (tautology | not) then condition("Reg") else empty end;

.[] | select (._type == "Register" or ._type == "RegisterArray") |
      select (.state == "AArch64" and
	      ($ARGS.named.REG == null or .name == $ARGS.named.REG)) |
      "# \(.name)",accessors,regcondition,walkreg

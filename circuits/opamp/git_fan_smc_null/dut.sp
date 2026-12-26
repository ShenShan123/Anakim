* AnalogGym amplifier with a series nulling resistor
* Adapted from pinned Git sources. See docs/git-circuits.md.
.subckt git_fan_smc_null ip im out bias vdd vss
${prefix}1 out n5 vdd vdd ${pmos} ${drive}
${prefix}2 n6 n7 vdd vdd ${pmos} ${mir}
${prefix}3 n8 n5 vdd vdd ${pmos} ${mir}
${prefix}4 n5 n9 vdd vdd ${pmos} ${mir}
${prefix}5 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}6 n10 ip n11 n11 ${pmos} ${inp}
${prefix}7 n12 im n11 n11 ${pmos} ${inp}
${prefix}8 n11 n7 vdd vdd ${pmos} ${mir}
${prefix}9 n13 n7 vdd vdd ${pmos} ${mir}
${prefix}10 n14 n7 vdd vdd ${pmos} ${mir}
${prefix}11 n15 n7 vdd vdd ${pmos} ${mir}
${prefix}12 n7 n7 vdd vdd ${pmos} ${mir}
${prefix}13 out n6 vss vss ${nmos} ${sink}
${prefix}14 n6 n8 vss vss ${nmos} ${tail}
${prefix}15 n8 n8 vss vss ${nmos} ${tail}
${prefix}16 n12 n15 vss vss ${nmos} ${tail}
${prefix}17 n9 n13 n12 vss ${nmos} ${tail}
${prefix}18 n10 n15 vss vss ${nmos} ${tail}
${prefix}19 n5 n13 n10 vss ${nmos} ${tail}
${prefix}20 n16 n15 vss vss ${nmos} ${tail}
${prefix}21 n13 n13 vss vss ${nmos} ${tail}
${prefix}22 n15 n13 n16 vss ${nmos} ${tail}
${prefix}23 n17 n15 vss vss ${nmos} ${tail}
${prefix}24 n14 n13 n17 vss ${nmos} ${tail}
G25 n7 vss cur='v(bias,vss)*10u/vd'
C26 n5 nullnode 'ccpf*1p'
Rnull nullnode out 15k
.ends git_fan_smc_null

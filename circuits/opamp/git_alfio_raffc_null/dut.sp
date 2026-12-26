* AnalogGym amplifier with a series nulling resistor
* Adapted from pinned Git sources. See docs/git-circuits.md.
.subckt git_alfio_raffc_null ip im out bias vdd vss
${prefix}1 out n5 vdd vdd ${pmos} ${drive}
${prefix}2 n6 n7 vdd vdd ${pmos} ${mir}
${prefix}3 n7 n5 vdd vdd ${pmos} ${mir}
${prefix}4 n5 n8 vdd vdd ${pmos} ${mir}
${prefix}5 n8 n8 vdd vdd ${pmos} ${mir}
${prefix}6 n9 ip n10 n10 ${pmos} ${inp}
${prefix}7 n11 im n10 n10 ${pmos} ${inp}
${prefix}8 n10 n12 vdd vdd ${pmos} ${mir}
${prefix}9 n13 n12 vdd vdd ${pmos} ${mir}
${prefix}10 n14 n12 vdd vdd ${pmos} ${mir}
${prefix}11 n15 n12 vdd vdd ${pmos} ${mir}
${prefix}12 n12 n12 vdd vdd ${pmos} ${mir}
${prefix}13 n7 n15 vss vss ${nmos} ${tail}
${prefix}14 out n6 vss vss ${nmos} ${sink}
${prefix}15 n6 n6 vss vss ${nmos} ${tail}
${prefix}16 n11 n15 vss vss ${nmos} ${tail}
${prefix}17 n8 n13 n11 vss ${nmos} ${tail}
${prefix}18 n9 n15 vss vss ${nmos} ${tail}
${prefix}19 n5 n13 n9 vss ${nmos} ${tail}
${prefix}20 n16 n15 vss vss ${nmos} ${tail}
${prefix}21 n13 n13 vss vss ${nmos} ${tail}
${prefix}22 n15 n13 n16 vss ${nmos} ${tail}
${prefix}23 n17 n15 vss vss ${nmos} ${tail}
${prefix}24 n14 n13 n17 vss ${nmos} ${tail}
G25 n12 vss cur='v(bias,vss)*10u/vd'
C26 n5 n7 'ccpf*1p'
C27 n9 nullnode 'ccpf*1p'
Rnull nullnode out 15k
.ends git_alfio_raffc_null

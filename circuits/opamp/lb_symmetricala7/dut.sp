* Adapted from LOADBench, see docs/source-audit.md for attribution and sizing changes.
.subckt lb_symmetricala7 ip im out bias vdd vss
Gb ib vss cur='v(bias,vss)*10u/vd'
${prefix}1 n6 n6 vss vss ${nmos} ${tail}
${prefix}2 n7 n7 vss vss ${nmos} ${tail}
${prefix}3 n8 n8 vss vss ${nmos} ${tail}
${prefix}4 n9 n9 vss vss ${nmos} ${tail}
${prefix}5 ib ib vdd vdd ${pmos} ${tail}
${prefix}6 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}7 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}8 n10 n7 n12 n12 ${nmos} ${tail}
${prefix}9 out n7 n13 n13 ${nmos} ${sink}
${prefix}10 n11 n8 vss vss ${nmos} ${tail}
${prefix}11 n13 n9 vss vss ${nmos} ${tail}
${prefix}12 n12 n6 vss vss ${nmos} ${tail}
${prefix}13 n6 im n14 n14 ${pmos} ${inp}
${prefix}14 n7 ib vdd vdd ${pmos} ${tail}
${prefix}15 n8 ib vdd vdd ${pmos} ${tail}
${prefix}16 out n11 n15 n15 ${pmos} ${drive}
${prefix}17 n9 ip n14 n14 ${pmos} ${inp}
${prefix}18 n14 ib vdd vdd ${pmos} ${tail}
${prefix}19 n15 n10 vdd vdd ${pmos} ${mir}
Cout out vss 'ccpf*1p'
.ends lb_symmetricala7

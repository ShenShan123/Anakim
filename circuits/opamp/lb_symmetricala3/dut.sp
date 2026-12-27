* Adapted from LOADBench, see docs/source-audit.md for attribution and sizing changes.
.subckt lb_symmetricala3 ip im out bias vdd vss
Gb ib vss cur='v(bias,vss)*10u/vd'
${prefix}1 n6 n6 vss vss ${nmos} ${tail}
${prefix}2 n7 n7 vss vss ${nmos} ${tail}
${prefix}3 n8 n8 vss vss ${nmos} ${tail}
${prefix}4 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}5 ib ib vdd vdd ${pmos} ${tail}
${prefix}6 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}7 n9 n6 vss vss ${nmos} ${tail}
${prefix}8 out n7 vss vss ${nmos} ${sink}
${prefix}9 n10 n8 vss vss ${nmos} ${tail}
${prefix}10 n6 im n11 n11 ${pmos} ${inp}
${prefix}11 out n10 n12 n12 ${pmos} ${drive}
${prefix}12 n7 ip n11 n11 ${pmos} ${inp}
${prefix}13 n8 ib vdd vdd ${pmos} ${tail}
${prefix}14 n11 ib vdd vdd ${pmos} ${tail}
${prefix}15 n12 n9 vdd vdd ${pmos} ${mir}
Cout out vss 'ccpf*1p'
.ends lb_symmetricala3

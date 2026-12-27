* Adapted from LOADBench, see docs/source-audit.md for attribution and sizing changes.
.subckt lb_a130 ip im out bias vdd vss
Gb ib vss cur='v(bias,vss)*10u/vd'
${prefix}1 n6 n6 n7 n7 ${nmos} ${tail}
${prefix}2 n7 n7 vss vss ${nmos} ${tail}
${prefix}3 ib ib vdd vdd ${pmos} ${tail}
${prefix}4 n8 n8 vdd vdd ${pmos} ${mir}
${prefix}5 out n6 n9 n9 ${nmos} ${sink}
${prefix}6 n10 n7 vss vss ${nmos} ${tail}
${prefix}7 n9 n7 vss vss ${nmos} ${tail}
${prefix}8 n11 n6 n10 n10 ${nmos} ${tail}
${prefix}9 n6 ib vdd vdd ${pmos} ${tail}
${prefix}10 out n11 n8 n8 ${pmos} ${drive}
${prefix}11 out im n12 n12 ${pmos} ${inp}
${prefix}12 n11 n8 vdd vdd ${pmos} ${mir}
${prefix}13 n11 ip n12 n12 ${pmos} ${inp}
${prefix}14 n12 ib vdd vdd ${pmos} ${tail}
Cout out vss 'ccpf*1p'
.ends lb_a130

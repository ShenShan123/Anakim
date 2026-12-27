* Adapted from LOADBench, see docs/source-audit.md for attribution and sizing changes.
.subckt lb_symmetricala2 ip im out bias vdd vss
Gb ib vss cur='v(bias,vss)*10u/vd'
${prefix}1 n6 n6 vss vss ${nmos} ${tail}
${prefix}2 n7 n7 vss vss ${nmos} ${tail}
${prefix}3 n8 n8 vss vss ${nmos} ${tail}
${prefix}4 ib ib vdd vdd ${pmos} ${tail}
${prefix}5 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}6 n9 n6 n10 n10 ${nmos} ${tail}
${prefix}7 out n6 n11 n11 ${nmos} ${sink}
${prefix}8 n11 n8 vss vss ${nmos} ${tail}
${prefix}9 n10 n7 vss vss ${nmos} ${tail}
${prefix}10 n6 ib vdd vdd ${pmos} ${tail}
${prefix}11 n7 im n12 n12 ${pmos} ${inp}
${prefix}12 out n9 vdd vdd ${pmos} ${drive}
${prefix}13 n8 ip n12 n12 ${pmos} ${inp}
${prefix}14 n12 ib vdd vdd ${pmos} ${tail}
Cout out vss 'ccpf*1p'
.ends lb_symmetricala2

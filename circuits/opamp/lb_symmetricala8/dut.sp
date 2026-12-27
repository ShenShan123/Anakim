* Adapted from LOADBench, see docs/source-audit.md for attribution and sizing changes.
.subckt lb_symmetricala8 ip im out bias vdd vss
Gb ib vss cur='v(bias,vss)*10u/vd'
${prefix}1 n6 n6 vss vss ${nmos} ${tail}
${prefix}2 n7 n7 vss vss ${nmos} ${tail}
${prefix}3 n8 n8 vss vss ${nmos} ${tail}
${prefix}4 ib ib vdd vdd ${pmos} ${tail}
${prefix}5 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}6 n10 n10 n9 n9 ${pmos} ${mir}
${prefix}7 n10 n6 n11 n11 ${nmos} ${tail}
${prefix}8 out n6 n12 n12 ${nmos} ${sink}
${prefix}9 n12 n8 vss vss ${nmos} ${tail}
${prefix}10 n11 n7 vss vss ${nmos} ${tail}
${prefix}11 n6 ib vdd vdd ${pmos} ${tail}
${prefix}12 n7 im n13 n13 ${pmos} ${inp}
${prefix}13 out n10 n14 n14 ${pmos} ${drive}
${prefix}14 n8 ip n13 n13 ${pmos} ${inp}
${prefix}15 n13 ib vdd vdd ${pmos} ${tail}
${prefix}16 n14 n9 vdd vdd ${pmos} ${mir}
Cout out vss 'ccpf*1p'
.ends lb_symmetricala8

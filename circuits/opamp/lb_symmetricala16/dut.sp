* Adapted from LOADBench, see docs/source-audit.md for attribution and sizing changes.
.subckt lb_symmetricala16 ip im out bias vdd vss
Gb vdd ib cur='v(bias,vss)*10u/vd'
${prefix}1 ib ib vss vss ${nmos} ${tail}
${prefix}2 n6 n6 vss vss ${nmos} ${tail}
${prefix}3 n7 n7 vss vss ${nmos} ${tail}
${prefix}4 n8 n8 vdd vdd ${pmos} ${mir}
${prefix}5 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}6 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}7 n8 im n11 n11 ${nmos} ${inp}
${prefix}8 out n6 n12 n12 ${nmos} ${sink}
${prefix}9 n9 ip n11 n11 ${nmos} ${inp}
${prefix}10 n10 ib vss vss ${nmos} ${tail}
${prefix}11 n11 ib vss vss ${nmos} ${tail}
${prefix}12 n12 n7 vss vss ${nmos} ${tail}
${prefix}13 n6 n10 vdd vdd ${pmos} ${mir}
${prefix}14 n7 n8 vdd vdd ${pmos} ${mir}
${prefix}15 out n9 vdd vdd ${pmos} ${drive}
Cout out vss 'ccpf*1p'
.ends lb_symmetricala16

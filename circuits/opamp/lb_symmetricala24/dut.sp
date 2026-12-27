* Adapted from LOADBench, see docs/source-audit.md for attribution and sizing changes.
.subckt lb_symmetricala24 ip im out bias vdd vss
Gb vdd ib cur='v(bias,vss)*10u/vd'
${prefix}1 ib ib vss vss ${nmos} ${tail}
${prefix}2 n6 n6 vss vss ${nmos} ${tail}
${prefix}3 n7 n7 n6 n6 ${nmos} ${tail}
${prefix}4 n8 n8 vdd vdd ${pmos} ${mir}
${prefix}5 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}6 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}7 n8 ib vss vss ${nmos} ${tail}
${prefix}8 n9 im n11 n11 ${nmos} ${inp}
${prefix}9 out n7 n12 n12 ${nmos} ${sink}
${prefix}10 n10 ip n11 n11 ${nmos} ${inp}
${prefix}11 n11 ib vss vss ${nmos} ${tail}
${prefix}12 n12 n6 vss vss ${nmos} ${tail}
${prefix}13 n7 n8 n13 n13 ${pmos} ${mir}
${prefix}14 out n8 n14 n14 ${pmos} ${drive}
${prefix}15 n14 n10 vdd vdd ${pmos} ${mir}
${prefix}16 n13 n9 vdd vdd ${pmos} ${mir}
Cout out vss 'ccpf*1p'
.ends lb_symmetricala24

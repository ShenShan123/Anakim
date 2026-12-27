* Adapted from LOADBench, see docs/source-audit.md for attribution and sizing changes.
.subckt lb_twostagea_a3_6 ip im out bias vdd vss
Gb ib vss cur='v(bias,vss)*10u/vd'
${prefix}1 n6 n6 vss vss ${nmos} ${tail}
${prefix}2 n7 n7 vss vss ${nmos} ${tail}
${prefix}3 n8 n8 vss vss ${nmos} ${tail}
${prefix}4 ib ib vdd vdd ${pmos} ${tail}
${prefix}5 n9 n9 n10 n10 ${pmos} ${mir}
${prefix}6 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}7 out n6 n12 n12 ${nmos} ${sink}
${prefix}8 n13 n6 n14 n14 ${nmos} ${tail}
${prefix}9 n9 n7 vss vss ${nmos} ${tail}
${prefix}10 n14 n8 vss vss ${nmos} ${tail}
${prefix}11 n12 n13 vss vss ${nmos} ${tail}
${prefix}12 n6 ib vdd vdd ${pmos} ${tail}
${prefix}13 out n9 n11 n11 ${pmos} ${drive}
${prefix}14 n13 ip n15 n15 ${pmos} ${inp}
${prefix}15 n7 ib vdd vdd ${pmos} ${tail}
${prefix}16 n8 im n15 n15 ${pmos} ${inp}
${prefix}17 n15 ib vdd vdd ${pmos} ${tail}
${prefix}18 n10 n11 vdd vdd ${pmos} ${mir}
C19 n13 out 'ccpf*1p'
.ends lb_twostagea_a3_6

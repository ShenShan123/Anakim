* Adapted from LOADBench, see docs/source-audit.md for attribution and sizing changes.
.subckt lb_twostagea_a4_5 ip im out bias vdd vss
Gb ib vss cur='v(bias,vss)*10u/vd'
${prefix}1 n6 n6 vss vss ${nmos} ${tail}
${prefix}2 n7 n7 n8 n8 ${nmos} ${tail}
${prefix}3 n8 n8 vss vss ${nmos} ${tail}
${prefix}4 ib ib vdd vdd ${pmos} ${tail}
${prefix}5 n9 n9 n10 n10 ${pmos} ${mir}
${prefix}6 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}7 out n12 vss vss ${nmos} ${sink}
${prefix}8 n12 n7 n13 n13 ${nmos} ${tail}
${prefix}9 n9 n6 vss vss ${nmos} ${tail}
${prefix}10 n13 n8 vss vss ${nmos} ${tail}
${prefix}11 out n9 n11 n11 ${pmos} ${drive}
${prefix}12 n12 ip n14 n14 ${pmos} ${inp}
${prefix}13 n6 ib vdd vdd ${pmos} ${tail}
${prefix}14 n7 im n14 n14 ${pmos} ${inp}
${prefix}15 n14 ib vdd vdd ${pmos} ${tail}
${prefix}16 n10 n11 vdd vdd ${pmos} ${mir}
C17 n12 out 'ccpf*1p'
.ends lb_twostagea_a4_5

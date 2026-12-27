* Adapted from LOADBench, see docs/source-audit.md for attribution and sizing changes.
.subckt lb_twostagea_a1_5 ip im out bias vdd vss
Gb ib vss cur='v(bias,vss)*10u/vd'
${prefix}1 n6 n6 vss vss ${nmos} ${tail}
${prefix}2 n7 n7 vss vss ${nmos} ${tail}
${prefix}3 ib ib vdd vdd ${pmos} ${tail}
${prefix}4 n8 n8 n9 n9 ${pmos} ${mir}
${prefix}5 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}6 out n11 vss vss ${nmos} ${sink}
${prefix}7 n11 n7 vss vss ${nmos} ${tail}
${prefix}8 n8 n6 vss vss ${nmos} ${tail}
${prefix}9 out n8 n10 n10 ${pmos} ${drive}
${prefix}10 n11 ip n12 n12 ${pmos} ${inp}
${prefix}11 n6 ib vdd vdd ${pmos} ${tail}
${prefix}12 n7 im n12 n12 ${pmos} ${inp}
${prefix}13 n12 ib vdd vdd ${pmos} ${tail}
${prefix}14 n9 n10 vdd vdd ${pmos} ${mir}
C15 n11 out 'ccpf*1p'
.ends lb_twostagea_a1_5

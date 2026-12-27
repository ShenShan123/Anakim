* Adapted from LOADBench, see docs/source-audit.md for attribution and sizing changes.
.subckt lb_twostagea_a3_2 ip im out bias vdd vss
Gb ib vss cur='v(bias,vss)*10u/vd'
${prefix}1 n6 n6 vss vss ${nmos} ${tail}
${prefix}2 n7 n7 vss vss ${nmos} ${tail}
${prefix}3 ib ib vdd vdd ${pmos} ${mir}
${prefix}4 out n6 n8 n8 ${nmos} ${sink}
${prefix}5 n9 n6 n10 n10 ${nmos} ${tail}
${prefix}6 n10 n7 vss vss ${nmos} ${tail}
${prefix}7 n8 n9 vss vss ${nmos} ${tail}
${prefix}8 n6 ib vdd vdd ${pmos} ${tail}
${prefix}9 out ib vdd vdd ${pmos} ${drive}
${prefix}10 n9 ip n11 n11 ${pmos} ${inp}
${prefix}11 n7 im n11 n11 ${pmos} ${inp}
${prefix}12 n11 ib vdd vdd ${pmos} ${tail}
C13 n9 out 'ccpf*1p'
.ends lb_twostagea_a3_2

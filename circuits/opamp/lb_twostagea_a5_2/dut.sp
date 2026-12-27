* Adapted from LOADBench, see docs/source-audit.md for attribution and sizing changes.
.subckt lb_twostagea_a5_2 ip im out bias vdd vss
Gb ib vss cur='v(bias,vss)*10u/vd'
${prefix}1 n6 n6 vss vss ${nmos} ${tail}
${prefix}2 ib ib vdd vdd ${pmos} ${mir}
${prefix}3 out n6 n7 n7 ${nmos} ${sink}
${prefix}4 n8 n6 n9 n9 ${nmos} ${tail}
${prefix}5 n9 n10 vss vss ${nmos} ${tail}
${prefix}6 n11 n10 vss vss ${nmos} ${tail}
${prefix}7 n10 n6 n11 n11 ${nmos} ${tail}
${prefix}8 n7 n8 vss vss ${nmos} ${tail}
${prefix}9 n6 ib vdd vdd ${pmos} ${tail}
${prefix}10 out ib vdd vdd ${pmos} ${drive}
${prefix}11 n8 ip n12 n12 ${pmos} ${inp}
${prefix}12 n10 im n12 n12 ${pmos} ${inp}
${prefix}13 n12 ib vdd vdd ${pmos} ${tail}
C14 n8 out 'ccpf*1p'
.ends lb_twostagea_a5_2

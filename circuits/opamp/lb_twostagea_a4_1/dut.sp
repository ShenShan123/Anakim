* Adapted from LOADBench, see docs/source-audit.md for attribution and sizing changes.
.subckt lb_twostagea_a4_1 ip im out bias vdd vss
Gb ib vss cur='v(bias,vss)*10u/vd'
${prefix}1 n6 n6 n7 n7 ${nmos} ${tail}
${prefix}2 n7 n7 vss vss ${nmos} ${tail}
${prefix}3 ib ib vdd vdd ${pmos} ${mir}
${prefix}4 out n8 vss vss ${nmos} ${sink}
${prefix}5 n8 n6 n9 n9 ${nmos} ${tail}
${prefix}6 n9 n7 vss vss ${nmos} ${tail}
${prefix}7 out ib vdd vdd ${pmos} ${drive}
${prefix}8 n8 ip n10 n10 ${pmos} ${inp}
${prefix}9 n6 im n10 n10 ${pmos} ${inp}
${prefix}10 n10 ib vdd vdd ${pmos} ${tail}
C11 n8 out 'ccpf*1p'
.ends lb_twostagea_a4_1

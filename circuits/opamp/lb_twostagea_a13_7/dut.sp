* Adapted from LOADBench, see docs/source-audit.md for attribution and sizing changes.
.subckt lb_twostagea_a13_7 ip im out bias vdd vss
Gb vdd ib cur='v(bias,vss)*10u/vd'
${prefix}1 ib ib vss vss ${nmos} ${tail}
${prefix}2 n6 n6 n7 n7 ${pmos} ${mir}
${prefix}3 n8 n8 vdd vdd ${pmos} ${mir}
${prefix}4 out ib vss vss ${nmos} ${sink}
${prefix}5 n9 ip n10 n10 ${nmos} ${inp}
${prefix}6 n6 im n10 n10 ${nmos} ${inp}
${prefix}7 n10 ib vss vss ${nmos} ${tail}
${prefix}8 out n9 vdd vdd ${pmos} ${drive}
${prefix}9 n9 n6 n8 n8 ${pmos} ${mir}
${prefix}10 n7 n8 vdd vdd ${pmos} ${mir}
C11 n9 out 'ccpf*1p'
.ends lb_twostagea_a13_7

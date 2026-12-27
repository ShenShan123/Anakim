* Adapted from LOADBench, see docs/source-audit.md for attribution and sizing changes.
.subckt lb_twostagea_a11_7 ip im out bias vdd vss
Gb vdd ib cur='v(bias,vss)*10u/vd'
${prefix}1 ib ib vss vss ${nmos} ${tail}
${prefix}2 n6 n6 n7 n7 ${pmos} ${mir}
${prefix}3 n7 n7 vdd vdd ${pmos} ${mir}
${prefix}4 out ib vss vss ${nmos} ${sink}
${prefix}5 n8 ip n9 n9 ${nmos} ${inp}
${prefix}6 n6 im n9 n9 ${nmos} ${inp}
${prefix}7 n9 ib vss vss ${nmos} ${tail}
${prefix}8 out n8 vdd vdd ${pmos} ${drive}
${prefix}9 n8 n6 n10 n10 ${pmos} ${mir}
${prefix}10 n10 n7 vdd vdd ${pmos} ${mir}
C11 n8 out 'ccpf*1p'
.ends lb_twostagea_a11_7

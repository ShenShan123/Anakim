* Adapted from LOADBench, see docs/source-audit.md for attribution and sizing changes.
.subckt lb_twostagea_a8_8 ip im out bias vdd vss
Gb vdd ib cur='v(bias,vss)*10u/vd'
${prefix}1 ib ib vss vss ${nmos} ${tail}
${prefix}2 n6 n6 vss vss ${nmos} ${tail}
${prefix}3 n7 n7 vdd vdd ${pmos} ${mir}
${prefix}4 n8 n8 vdd vdd ${pmos} ${mir}
${prefix}5 out n6 n9 n9 ${nmos} ${sink}
${prefix}6 n10 ip n11 n11 ${nmos} ${inp}
${prefix}7 n7 ib vss vss ${nmos} ${tail}
${prefix}8 n8 im n11 n11 ${nmos} ${inp}
${prefix}9 n11 ib vss vss ${nmos} ${tail}
${prefix}10 n9 ib vss vss ${nmos} ${tail}
${prefix}11 n6 n7 vdd vdd ${pmos} ${mir}
${prefix}12 out n10 vdd vdd ${pmos} ${drive}
${prefix}13 n10 n8 vdd vdd ${pmos} ${mir}
C14 n10 out 'ccpf*1p'
.ends lb_twostagea_a8_8

* Adapted from LOADBench, see docs/source-audit.md for attribution and sizing changes.
.subckt lb_twostagea_a29_7 ip im out bias vdd vss
Gb vdd ib cur='v(bias,vss)*10u/vd'
${prefix}1 ib ib vss vss ${nmos} ${tail}
${prefix}2 n6 n6 vss vss ${nmos} ${tail}
${prefix}3 n7 n7 vdd vdd ${pmos} ${mir}
${prefix}4 n8 n8 vdd vdd ${pmos} ${mir}
${prefix}5 out ib vss vss ${nmos} ${sink}
${prefix}6 n9 ip n10 n10 ${nmos} ${inp}
${prefix}7 n7 ib vss vss ${nmos} ${tail}
${prefix}8 n11 ib vss vss ${nmos} ${tail}
${prefix}9 n8 im n10 n10 ${nmos} ${inp}
${prefix}10 n10 n6 n11 n11 ${nmos} ${tail}
${prefix}11 n6 n7 vdd vdd ${pmos} ${mir}
${prefix}12 out n9 vdd vdd ${pmos} ${drive}
${prefix}13 n9 n8 vdd vdd ${pmos} ${mir}
C14 n9 out 'ccpf*1p'
.ends lb_twostagea_a29_7

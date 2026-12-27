* Adapted from LOADBench, see docs/source-audit.md for attribution and sizing changes.
.subckt lb_twostagea_a33_7 ip im out bias vdd vss
Gb vdd ib cur='v(bias,vss)*10u/vd'
${prefix}1 ib ib vss vss ${nmos} ${tail}
${prefix}2 n6 n6 vss vss ${nmos} ${tail}
${prefix}3 n7 n7 vdd vdd ${pmos} ${mir}
${prefix}4 n8 n8 vdd vdd ${pmos} ${mir}
${prefix}5 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}6 n7 ib vss vss ${nmos} ${tail}
${prefix}7 out ib vss vss ${nmos} ${sink}
${prefix}8 n10 ip n11 n11 ${nmos} ${inp}
${prefix}9 n8 ib vss vss ${nmos} ${tail}
${prefix}10 n9 im n11 n11 ${nmos} ${inp}
${prefix}11 n12 ib vss vss ${nmos} ${tail}
${prefix}12 n11 n6 n12 n12 ${nmos} ${tail}
${prefix}13 out n10 vdd vdd ${pmos} ${drive}
${prefix}14 n10 n7 n13 n13 ${pmos} ${mir}
${prefix}15 n6 n8 vdd vdd ${pmos} ${mir}
${prefix}16 n13 n9 vdd vdd ${pmos} ${mir}
C17 n10 out 'ccpf*1p'
.ends lb_twostagea_a33_7

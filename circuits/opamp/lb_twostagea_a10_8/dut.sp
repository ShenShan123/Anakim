* Adapted from LOADBench, see docs/source-audit.md for attribution and sizing changes.
.subckt lb_twostagea_a10_8 ip im out bias vdd vss
Gb vdd ib cur='v(bias,vss)*10u/vd'
${prefix}1 ib ib vss vss ${nmos} ${tail}
${prefix}2 n6 n6 vss vss ${nmos} ${tail}
${prefix}3 n7 n7 vdd vdd ${pmos} ${mir}
${prefix}4 n8 n8 vdd vdd ${pmos} ${mir}
${prefix}5 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}6 n7 ib vss vss ${nmos} ${tail}
${prefix}7 out n6 n10 n10 ${nmos} ${sink}
${prefix}8 n11 ip n12 n12 ${nmos} ${inp}
${prefix}9 n8 ib vss vss ${nmos} ${tail}
${prefix}10 n9 im n12 n12 ${nmos} ${inp}
${prefix}11 n12 ib vss vss ${nmos} ${tail}
${prefix}12 n10 ib vss vss ${nmos} ${tail}
${prefix}13 n6 n8 vdd vdd ${pmos} ${mir}
${prefix}14 out n11 vdd vdd ${pmos} ${drive}
${prefix}15 n11 n7 n13 n13 ${pmos} ${mir}
${prefix}16 n13 n9 vdd vdd ${pmos} ${mir}
C17 n11 out 'ccpf*1p'
.ends lb_twostagea_a10_8

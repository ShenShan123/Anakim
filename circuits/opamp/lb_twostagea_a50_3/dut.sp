* Adapted from LOADBench, see docs/source-audit.md for attribution and sizing changes.
.subckt lb_twostagea_a50_3 ip im out bias vdd vss
Gb vdd ib cur='v(bias,vss)*10u/vd'
${prefix}1 ib ib vss vss ${nmos} ${tail}
${prefix}2 n6 n6 vss vss ${nmos} ${tail}
${prefix}3 n7 n7 n8 n8 ${pmos} ${mir}
${prefix}4 n8 n8 vdd vdd ${pmos} ${mir}
${prefix}5 out n9 vss vss ${nmos} ${sink}
${prefix}6 n7 ib vss vss ${nmos} ${tail}
${prefix}7 n9 n6 vss vss ${nmos} ${tail}
${prefix}8 n10 im n11 n11 ${nmos} ${inp}
${prefix}9 n12 ip n11 n11 ${nmos} ${inp}
${prefix}10 n11 ib vss vss ${nmos} ${tail}
${prefix}11 out n7 n13 n13 ${pmos} ${drive}
${prefix}12 n9 n7 n12 n12 ${pmos} ${mir}
${prefix}13 n6 n7 n10 n10 ${pmos} ${mir}
${prefix}14 n10 n8 vdd vdd ${pmos} ${mir}
${prefix}15 n12 n8 vdd vdd ${pmos} ${mir}
${prefix}16 n13 n8 vdd vdd ${pmos} ${mir}
C17 n9 out 'ccpf*1p'
.ends lb_twostagea_a50_3

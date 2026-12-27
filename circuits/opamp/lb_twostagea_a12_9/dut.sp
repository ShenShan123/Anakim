* Adapted from LOADBench, see docs/source-audit.md for attribution and sizing changes.
.subckt lb_twostagea_a12_9 ip im out bias vdd vss
Gb vdd ib cur='v(bias,vss)*10u/vd'
${prefix}1 ib ib vss vss ${nmos} ${tail}
${prefix}2 n6 n6 n7 n7 ${nmos} ${tail}
${prefix}3 n8 n8 vss vss ${nmos} ${tail}
${prefix}4 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}5 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}6 out n6 n8 n8 ${nmos} ${sink}
${prefix}7 n9 ib vss vss ${nmos} ${tail}
${prefix}8 n11 ip n12 n12 ${nmos} ${inp}
${prefix}9 n10 ib vss vss ${nmos} ${tail}
${prefix}10 n13 im n12 n12 ${nmos} ${inp}
${prefix}11 n12 ib vss vss ${nmos} ${tail}
${prefix}12 n7 n8 vss vss ${nmos} ${tail}
${prefix}13 out n11 vdd vdd ${pmos} ${drive}
${prefix}14 n11 n9 n14 n14 ${pmos} ${mir}
${prefix}15 n6 n10 vdd vdd ${pmos} ${mir}
${prefix}16 n14 n13 vdd vdd ${pmos} ${mir}
${prefix}17 n15 n13 vdd vdd ${pmos} ${mir}
${prefix}18 n13 n9 n15 n15 ${pmos} ${mir}
C19 n11 out 'ccpf*1p'
.ends lb_twostagea_a12_9

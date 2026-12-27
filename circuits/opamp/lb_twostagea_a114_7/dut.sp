* Adapted from LOADBench, see docs/source-audit.md for attribution and sizing changes.
.subckt lb_twostagea_a114_7 ip im out bias vdd vss
Gb vdd ib cur='v(bias,vss)*10u/vd'
${prefix}1 ib ib vss vss ${nmos} ${tail}
${prefix}2 n6 n6 n7 n7 ${nmos} ${tail}
${prefix}3 n8 n8 vss vss ${nmos} ${tail}
${prefix}4 n9 n9 n10 n10 ${nmos} ${tail}
${prefix}5 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}6 n12 n12 vdd vdd ${pmos} ${mir}
${prefix}7 n11 ib vss vss ${nmos} ${tail}
${prefix}8 out ib vss vss ${nmos} ${sink}
${prefix}9 n13 n9 n14 n14 ${nmos} ${tail}
${prefix}10 n10 n6 n8 n8 ${nmos} ${tail}
${prefix}11 n12 n9 n15 n15 ${nmos} ${tail}
${prefix}12 n15 im n10 n10 ${nmos} ${inp}
${prefix}13 n14 ip n10 n10 ${nmos} ${inp}
${prefix}14 n7 n8 vss vss ${nmos} ${tail}
${prefix}15 out n13 vdd vdd ${pmos} ${drive}
${prefix}16 n13 n12 vdd vdd ${pmos} ${mir}
${prefix}17 n6 n11 vdd vdd ${pmos} ${mir}
${prefix}18 n9 n11 vdd vdd ${pmos} ${mir}
C19 n13 out 'ccpf*1p'
.ends lb_twostagea_a114_7

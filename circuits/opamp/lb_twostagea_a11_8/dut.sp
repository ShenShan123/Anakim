* Adapted from LOADBench, see docs/source-audit.md for attribution and sizing changes.
.subckt lb_twostagea_a11_8 ip im out bias vdd vss
Gb vdd ib cur='v(bias,vss)*10u/vd'
${prefix}1 ib ib vss vss ${nmos} ${tail}
${prefix}2 n6 n6 vss vss ${nmos} ${tail}
${prefix}3 n7 n7 vdd vdd ${pmos} ${mir}
${prefix}4 n8 n8 n9 n9 ${pmos} ${mir}
${prefix}5 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}6 out n6 n10 n10 ${nmos} ${sink}
${prefix}7 n11 ip n12 n12 ${nmos} ${inp}
${prefix}8 n7 ib vss vss ${nmos} ${tail}
${prefix}9 n8 im n12 n12 ${nmos} ${inp}
${prefix}10 n12 ib vss vss ${nmos} ${tail}
${prefix}11 n10 ib vss vss ${nmos} ${tail}
${prefix}12 out n11 vdd vdd ${pmos} ${drive}
${prefix}13 n11 n8 n13 n13 ${pmos} ${mir}
${prefix}14 n6 n7 vdd vdd ${pmos} ${mir}
${prefix}15 n13 n9 vdd vdd ${pmos} ${mir}
C16 n11 out 'ccpf*1p'
.ends lb_twostagea_a11_8

* Adapted from LOADBench, see docs/source-audit.md for attribution and sizing changes.
.subckt lb_twostagea_a44_7 ip im out bias vdd vss
Gb ib vss cur='v(bias,vss)*10u/vd'
${prefix}1 n6 n6 vss vss ${nmos} ${tail}
${prefix}2 n7 n7 vss vss ${nmos} ${tail}
${prefix}3 ib ib vdd vdd ${pmos} ${tail}
${prefix}4 n8 n8 vdd vdd ${pmos} ${mir}
${prefix}5 out n6 vss vss ${nmos} ${sink}
${prefix}6 n9 n7 n10 n10 ${nmos} ${tail}
${prefix}7 n11 n7 n12 n12 ${nmos} ${tail}
${prefix}8 n12 n6 vss vss ${nmos} ${tail}
${prefix}9 n10 n6 vss vss ${nmos} ${tail}
${prefix}10 n6 ib vdd vdd ${pmos} ${tail}
${prefix}11 out n9 vdd vdd ${pmos} ${drive}
${prefix}12 n9 n11 n8 n8 ${pmos} ${mir}
${prefix}13 n7 ib vdd vdd ${pmos} ${tail}
${prefix}14 n11 n8 vdd vdd ${pmos} ${mir}
${prefix}15 n12 im n13 n13 ${pmos} ${inp}
${prefix}16 n10 ip n13 n13 ${pmos} ${inp}
${prefix}17 n13 ib vdd vdd ${pmos} ${tail}
C18 n9 out 'ccpf*1p'
.ends lb_twostagea_a44_7

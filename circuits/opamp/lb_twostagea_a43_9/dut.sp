* Adapted from LOADBench, see docs/source-audit.md for attribution and sizing changes.
.subckt lb_twostagea_a43_9 ip im out bias vdd vss
Gb ib vss cur='v(bias,vss)*10u/vd'
${prefix}1 n6 n6 n7 n7 ${nmos} ${tail}
${prefix}2 n8 n8 n9 n9 ${nmos} ${tail}
${prefix}3 n10 n10 vss vss ${nmos} ${tail}
${prefix}4 n7 n7 vss vss ${nmos} ${tail}
${prefix}5 ib ib vdd vdd ${pmos} ${tail}
${prefix}6 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}7 out n8 n10 n10 ${nmos} ${sink}
${prefix}8 n12 n6 n13 n13 ${nmos} ${tail}
${prefix}9 n11 n6 n14 n14 ${nmos} ${tail}
${prefix}10 n14 n7 vss vss ${nmos} ${tail}
${prefix}11 n13 n7 vss vss ${nmos} ${tail}
${prefix}12 n9 n10 vss vss ${nmos} ${tail}
${prefix}13 n6 ib vdd vdd ${pmos} ${tail}
${prefix}14 out n12 vdd vdd ${pmos} ${drive}
${prefix}15 n12 n11 vdd vdd ${pmos} ${mir}
${prefix}16 n8 ib vdd vdd ${pmos} ${tail}
${prefix}17 n14 im n15 n15 ${pmos} ${inp}
${prefix}18 n13 ip n15 n15 ${pmos} ${inp}
${prefix}19 n15 ib vdd vdd ${pmos} ${tail}
C20 n12 out 'ccpf*1p'
.ends lb_twostagea_a43_9

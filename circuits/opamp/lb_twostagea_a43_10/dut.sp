* Adapted from LOADBench, see docs/source-audit.md for attribution and sizing changes.
.subckt lb_twostagea_a43_10 ip im out bias vdd vss
Gb ib vss cur='v(bias,vss)*10u/vd'
${prefix}1 n6 n6 vss vss ${nmos} ${tail}
${prefix}2 n7 n7 vss vss ${nmos} ${tail}
${prefix}3 ib ib vdd vdd ${pmos} ${tail}
${prefix}4 n8 n8 vdd vdd ${pmos} ${mir}
${prefix}5 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}6 out n7 vss vss ${nmos} ${sink}
${prefix}7 n10 n6 n11 n11 ${nmos} ${tail}
${prefix}8 n8 n7 vss vss ${nmos} ${tail}
${prefix}9 n9 n6 n12 n12 ${nmos} ${tail}
${prefix}10 n12 n7 vss vss ${nmos} ${tail}
${prefix}11 n11 n7 vss vss ${nmos} ${tail}
${prefix}12 n6 ib vdd vdd ${pmos} ${tail}
${prefix}13 out n8 n13 n13 ${pmos} ${drive}
${prefix}14 n10 n9 vdd vdd ${pmos} ${mir}
${prefix}15 n7 ib vdd vdd ${pmos} ${tail}
${prefix}16 n12 im n14 n14 ${pmos} ${inp}
${prefix}17 n11 ip n14 n14 ${pmos} ${inp}
${prefix}18 n14 ib vdd vdd ${pmos} ${tail}
${prefix}19 n13 n10 vdd vdd ${pmos} ${mir}
C20 n10 out 'ccpf*1p'
.ends lb_twostagea_a43_10

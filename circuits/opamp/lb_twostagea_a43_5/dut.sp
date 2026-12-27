* Adapted from LOADBench, see docs/source-audit.md for attribution and sizing changes.
.subckt lb_twostagea_a43_5 ip im out bias vdd vss
Gb vdd ib cur='v(bias,vss)*10u/vd'
${prefix}1 ib ib n6 n6 ${nmos} ${tail}
${prefix}2 n6 n6 vss vss ${nmos} ${tail}
${prefix}3 n7 n7 n8 n8 ${pmos} ${mir}
${prefix}4 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}5 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}6 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}7 out n12 vss vss ${nmos} ${sink}
${prefix}8 n12 ib n13 n13 ${nmos} ${tail}
${prefix}9 n7 n6 vss vss ${nmos} ${tail}
${prefix}10 n10 n6 vss vss ${nmos} ${tail}
${prefix}11 n11 ib n14 n14 ${nmos} ${tail}
${prefix}12 n14 n6 vss vss ${nmos} ${tail}
${prefix}13 n13 n6 vss vss ${nmos} ${tail}
${prefix}14 out n7 n9 n9 ${pmos} ${drive}
${prefix}15 n12 n11 vdd vdd ${pmos} ${mir}
${prefix}16 n14 im n15 n15 ${pmos} ${inp}
${prefix}17 n13 ip n15 n15 ${pmos} ${inp}
${prefix}18 n15 n10 vdd vdd ${pmos} ${mir}
${prefix}19 n8 n9 vdd vdd ${pmos} ${mir}
C20 n12 out 'ccpf*1p'
.ends lb_twostagea_a43_5

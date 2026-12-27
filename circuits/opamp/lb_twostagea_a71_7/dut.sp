* Adapted from LOADBench, see docs/source-audit.md for attribution and sizing changes.
.subckt lb_twostagea_a71_7 ip im out bias vdd vss
Gb ib vss cur='v(bias,vss)*10u/vd'
${prefix}1 n6 n6 vss vss ${nmos} ${tail}
${prefix}2 n7 n7 vss vss ${nmos} ${tail}
${prefix}3 n8 n8 vss vss ${nmos} ${tail}
${prefix}4 ib ib n9 n9 ${pmos} ${tail}
${prefix}5 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}6 out n7 vss vss ${nmos} ${sink}
${prefix}7 n10 n8 vss vss ${nmos} ${tail}
${prefix}8 n11 n7 vss vss ${nmos} ${tail}
${prefix}9 n12 im n13 n13 ${nmos} ${inp}
${prefix}10 n14 ip n13 n13 ${nmos} ${inp}
${prefix}11 n13 n6 n11 n11 ${nmos} ${tail}
${prefix}12 out n10 vdd vdd ${pmos} ${drive}
${prefix}13 n10 ib n14 n14 ${pmos} ${tail}
${prefix}14 n6 n9 vdd vdd ${pmos} ${mir}
${prefix}15 n7 n9 vdd vdd ${pmos} ${mir}
${prefix}16 n8 ib n12 n12 ${pmos} ${tail}
${prefix}17 n12 n9 vdd vdd ${pmos} ${mir}
${prefix}18 n14 n9 vdd vdd ${pmos} ${mir}
C19 n10 out 'ccpf*1p'
.ends lb_twostagea_a71_7

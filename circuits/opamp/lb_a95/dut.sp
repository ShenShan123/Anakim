* Adapted from LOADBench, see docs/source-audit.md for attribution and sizing changes.
.subckt lb_a95 ip im out bias vdd vss
Gb vdd ib cur='v(bias,vss)*10u/vd'
${prefix}1 ib ib vss vss ${nmos} ${tail}
${prefix}2 n6 n6 n7 n7 ${nmos} ${tail}
${prefix}3 n8 n8 vdd vdd ${pmos} ${mir}
${prefix}4 n9 n9 n10 n10 ${pmos} ${mir}
${prefix}5 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}6 out n6 n11 n11 ${nmos} ${sink}
${prefix}7 n8 ib vss vss ${nmos} ${tail}
${prefix}8 n7 ib vss vss ${nmos} ${tail}
${prefix}9 n9 n6 n12 n12 ${nmos} ${tail}
${prefix}10 n12 ip n7 n7 ${nmos} ${inp}
${prefix}11 n11 im n7 n7 ${nmos} ${inp}
${prefix}12 out n9 n13 n13 ${pmos} ${drive}
${prefix}13 n6 n8 vdd vdd ${pmos} ${mir}
${prefix}14 n13 n10 vdd vdd ${pmos} ${mir}
Cout out vss 'ccpf*1p'
.ends lb_a95

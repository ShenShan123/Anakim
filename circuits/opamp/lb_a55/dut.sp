* Adapted from LOADBench, see docs/source-audit.md for attribution and sizing changes.
.subckt lb_a55 ip im out bias vdd vss
Gb vdd ib cur='v(bias,vss)*10u/vd'
${prefix}1 ib ib vss vss ${nmos} ${tail}
${prefix}2 n6 n6 vss vss ${nmos} ${tail}
${prefix}3 n7 n7 n8 n8 ${nmos} ${tail}
${prefix}4 n9 n9 n10 n10 ${pmos} ${mir}
${prefix}5 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}6 n9 ib vss vss ${nmos} ${tail}
${prefix}7 out n7 n6 n6 ${nmos} ${sink}
${prefix}8 n8 n6 vss vss ${nmos} ${tail}
${prefix}9 n11 ip n12 n12 ${nmos} ${inp}
${prefix}10 n13 im n12 n12 ${nmos} ${inp}
${prefix}11 n12 ib vss vss ${nmos} ${tail}
${prefix}12 out n9 n13 n13 ${pmos} ${drive}
${prefix}13 n7 n9 n11 n11 ${pmos} ${mir}
${prefix}14 n11 n10 vdd vdd ${pmos} ${mir}
${prefix}15 n13 n10 vdd vdd ${pmos} ${mir}
Cout out vss 'ccpf*1p'
.ends lb_a55

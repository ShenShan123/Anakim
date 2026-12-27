* Adapted from LOADBench, see docs/source-audit.md for attribution and sizing changes.
.subckt lb_a93 ip im out bias vdd vss
Gb vdd ib cur='v(bias,vss)*10u/vd'
${prefix}1 ib ib vss vss ${nmos} ${tail}
${prefix}2 n6 n6 n7 n7 ${nmos} ${tail}
${prefix}3 n8 n8 vdd vdd ${pmos} ${mir}
${prefix}4 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}5 out n6 n10 n10 ${nmos} ${sink}
${prefix}6 n8 ib vss vss ${nmos} ${tail}
${prefix}7 n7 ib vss vss ${nmos} ${tail}
${prefix}8 n11 n6 n12 n12 ${nmos} ${tail}
${prefix}9 n12 ip n7 n7 ${nmos} ${inp}
${prefix}10 n10 im n7 n7 ${nmos} ${inp}
${prefix}11 out n11 n9 n9 ${pmos} ${drive}
${prefix}12 n6 n8 vdd vdd ${pmos} ${mir}
${prefix}13 n11 n9 vdd vdd ${pmos} ${mir}
Cout out vss 'ccpf*1p'
.ends lb_a93

* Adapted from LOADBench, see docs/source-audit.md for attribution and sizing changes.
.subckt lb_a116 ip im out bias vdd vss
Gb vdd ib cur='v(bias,vss)*10u/vd'
${prefix}1 ib ib n6 n6 ${nmos} ${tail}
${prefix}2 n7 n7 vss vss ${nmos} ${tail}
${prefix}3 n8 n8 n9 n9 ${nmos} ${tail}
${prefix}4 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}5 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}6 n10 n7 vss vss ${nmos} ${tail}
${prefix}7 out n8 n12 n12 ${nmos} ${sink}
${prefix}8 n9 ib n7 n7 ${nmos} ${tail}
${prefix}9 n13 n8 n14 n14 ${nmos} ${tail}
${prefix}10 n14 ip n9 n9 ${nmos} ${inp}
${prefix}11 n12 im n9 n9 ${nmos} ${inp}
${prefix}12 n6 n7 vss vss ${nmos} ${tail}
${prefix}13 out n13 n11 n11 ${pmos} ${drive}
${prefix}14 n8 n10 vdd vdd ${pmos} ${mir}
${prefix}15 n13 n11 vdd vdd ${pmos} ${mir}
Cout out vss 'ccpf*1p'
.ends lb_a116

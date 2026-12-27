* Adapted from LOADBench, see docs/source-audit.md for attribution and sizing changes.
.subckt lb_a75 ip im out bias vdd vss
Gb ib vss cur='v(bias,vss)*10u/vd'
${prefix}1 n6 n6 vss vss ${nmos} ${tail}
${prefix}2 n7 n7 vss vss ${nmos} ${tail}
${prefix}3 n8 n8 vss vss ${nmos} ${tail}
${prefix}4 ib ib n9 n9 ${pmos} ${tail}
${prefix}5 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}6 out n7 n10 n10 ${nmos} ${sink}
${prefix}7 n11 n6 vss vss ${nmos} ${tail}
${prefix}8 n10 n8 vss vss ${nmos} ${tail}
${prefix}9 n12 ip n13 n13 ${nmos} ${inp}
${prefix}10 n14 im n13 n13 ${nmos} ${inp}
${prefix}11 n13 n7 n11 n11 ${nmos} ${tail}
${prefix}12 out ib n14 n14 ${pmos} ${drive}
${prefix}13 n6 n9 vdd vdd ${pmos} ${mir}
${prefix}14 n7 n9 vdd vdd ${pmos} ${mir}
${prefix}15 n8 ib n12 n12 ${pmos} ${tail}
${prefix}16 n12 n9 vdd vdd ${pmos} ${mir}
${prefix}17 n14 n9 vdd vdd ${pmos} ${mir}
Cout out vss 'ccpf*1p'
.ends lb_a75

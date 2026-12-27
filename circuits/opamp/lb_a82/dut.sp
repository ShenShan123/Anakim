* Adapted from LOADBench, see docs/source-audit.md for attribution and sizing changes.
.subckt lb_a82 ip im out bias vdd vss
Gb vdd ib cur='v(bias,vss)*10u/vd'
${prefix}1 ib ib n6 n6 ${nmos} ${tail}
${prefix}2 n7 n7 vss vss ${nmos} ${tail}
${prefix}3 n8 n8 vss vss ${nmos} ${tail}
${prefix}4 n9 n9 n10 n10 ${nmos} ${tail}
${prefix}5 n11 n11 n12 n12 ${pmos} ${mir}
${prefix}6 n12 n12 vdd vdd ${pmos} ${mir}
${prefix}7 n11 n7 vss vss ${nmos} ${tail}
${prefix}8 out n9 n8 n8 ${nmos} ${sink}
${prefix}9 n10 n8 vss vss ${nmos} ${tail}
${prefix}10 n13 ip n14 n14 ${nmos} ${inp}
${prefix}11 n15 im n14 n14 ${nmos} ${inp}
${prefix}12 n14 ib n7 n7 ${nmos} ${tail}
${prefix}13 n6 n7 vss vss ${nmos} ${tail}
${prefix}14 out n11 n15 n15 ${pmos} ${drive}
${prefix}15 n9 n11 n13 n13 ${pmos} ${mir}
${prefix}16 n13 n12 vdd vdd ${pmos} ${mir}
${prefix}17 n15 n12 vdd vdd ${pmos} ${mir}
Cout out vss 'ccpf*1p'
.ends lb_a82

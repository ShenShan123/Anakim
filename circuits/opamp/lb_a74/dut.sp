* Adapted from LOADBench, see docs/source-audit.md for attribution and sizing changes.
.subckt lb_a74 ip im out bias vdd vss
Gb vdd ib cur='v(bias,vss)*10u/vd'
${prefix}1 ib ib n6 n6 ${nmos} ${tail}
${prefix}2 n7 n7 vss vss ${nmos} ${tail}
${prefix}3 n8 n8 vss vss ${nmos} ${tail}
${prefix}4 n9 n9 n10 n10 ${pmos} ${mir}
${prefix}5 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}6 out n11 n8 n8 ${nmos} ${sink}
${prefix}7 n9 n7 vss vss ${nmos} ${tail}
${prefix}8 n11 n8 vss vss ${nmos} ${tail}
${prefix}9 n12 ip n13 n13 ${nmos} ${inp}
${prefix}10 n14 im n13 n13 ${nmos} ${inp}
${prefix}11 n13 ib n7 n7 ${nmos} ${tail}
${prefix}12 n6 n7 vss vss ${nmos} ${tail}
${prefix}13 out n9 n14 n14 ${pmos} ${drive}
${prefix}14 n11 n9 n12 n12 ${pmos} ${mir}
${prefix}15 n12 n10 vdd vdd ${pmos} ${mir}
${prefix}16 n14 n10 vdd vdd ${pmos} ${mir}
Cout out vss 'ccpf*1p'
.ends lb_a74

* Adapted from LOADBench, see docs/source-audit.md for attribution and sizing changes.
.subckt lb_a76 ip im out bias vdd vss
Gb ib vss cur='v(bias,vss)*10u/vd'
${prefix}1 n6 n6 vss vss ${nmos} ${tail}
${prefix}2 n7 n7 n8 n8 ${nmos} ${tail}
${prefix}3 n9 n9 vss vss ${nmos} ${tail}
${prefix}4 n10 n10 vss vss ${nmos} ${tail}
${prefix}5 ib ib n11 n11 ${pmos} ${tail}
${prefix}6 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}7 out n6 n12 n12 ${nmos} ${sink}
${prefix}8 n12 n10 vss vss ${nmos} ${tail}
${prefix}9 n13 ip n14 n14 ${nmos} ${inp}
${prefix}10 n15 im n14 n14 ${nmos} ${inp}
${prefix}11 n14 n7 n9 n9 ${nmos} ${tail}
${prefix}12 n8 n9 vss vss ${nmos} ${tail}
${prefix}13 n6 n11 vdd vdd ${pmos} ${mir}
${prefix}14 out ib n15 n15 ${pmos} ${drive}
${prefix}15 n7 n11 vdd vdd ${pmos} ${mir}
${prefix}16 n10 ib n13 n13 ${pmos} ${tail}
${prefix}17 n13 n11 vdd vdd ${pmos} ${mir}
${prefix}18 n15 n11 vdd vdd ${pmos} ${mir}
Cout out vss 'ccpf*1p'
.ends lb_a76

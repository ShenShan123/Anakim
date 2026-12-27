* Adapted from LOADBench, see docs/source-audit.md for attribution and sizing changes.
.subckt lb_a115 ip im out bias vdd vss
Gb vdd ib cur='v(bias,vss)*10u/vd'
${prefix}1 ib ib n6 n6 ${nmos} ${tail}
${prefix}2 n6 n6 vss vss ${nmos} ${tail}
${prefix}3 n7 n7 n8 n8 ${nmos} ${tail}
${prefix}4 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}5 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}6 out n7 n11 n11 ${nmos} ${sink}
${prefix}7 n9 n6 vss vss ${nmos} ${tail}
${prefix}8 n8 ib n12 n12 ${nmos} ${tail}
${prefix}9 n12 n6 vss vss ${nmos} ${tail}
${prefix}10 n13 n7 n14 n14 ${nmos} ${tail}
${prefix}11 n14 ip n8 n8 ${nmos} ${inp}
${prefix}12 n11 im n8 n8 ${nmos} ${inp}
${prefix}13 out n13 n10 n10 ${pmos} ${drive}
${prefix}14 n7 n9 vdd vdd ${pmos} ${mir}
${prefix}15 n13 n10 vdd vdd ${pmos} ${mir}
Cout out vss 'ccpf*1p'
.ends lb_a115

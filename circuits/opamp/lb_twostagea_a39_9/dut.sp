* Adapted from LOADBench, see docs/source-audit.md for attribution and sizing changes.
.subckt lb_twostagea_a39_9 ip im out bias vdd vss
Gb vdd ib cur='v(bias,vss)*10u/vd'
${prefix}1 ib ib n6 n6 ${nmos} ${tail}
${prefix}2 n7 n7 n8 n8 ${nmos} ${tail}
${prefix}3 n9 n9 vss vss ${nmos} ${tail}
${prefix}4 n6 n6 vss vss ${nmos} ${tail}
${prefix}5 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}6 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}7 n12 n12 n13 n13 ${pmos} ${mir}
${prefix}8 n14 ip n15 n15 ${nmos} ${inp}
${prefix}9 out n7 n9 n9 ${nmos} ${sink}
${prefix}10 n10 n6 vss vss ${nmos} ${tail}
${prefix}11 n16 n6 vss vss ${nmos} ${tail}
${prefix}12 n12 im n15 n15 ${nmos} ${inp}
${prefix}13 n15 ib n16 n16 ${nmos} ${tail}
${prefix}14 n8 n9 vss vss ${nmos} ${tail}
${prefix}15 n14 n12 n11 n11 ${pmos} ${mir}
${prefix}16 out n14 vdd vdd ${pmos} ${drive}
${prefix}17 n7 n10 vdd vdd ${pmos} ${mir}
${prefix}18 n13 n11 vdd vdd ${pmos} ${mir}
C19 out vss 'ccpf*1p'
.ends lb_twostagea_a39_9

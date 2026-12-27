* Adapted from LOADBench, see docs/source-audit.md for attribution and sizing changes.
.subckt lb_twostagea_a30_8 ip im out bias vdd vss
Gb vdd ib cur='v(bias,vss)*10u/vd'
${prefix}1 ib ib n6 n6 ${nmos} ${tail}
${prefix}2 n7 n7 n8 n8 ${nmos} ${tail}
${prefix}3 n9 n9 vss vss ${nmos} ${tail}
${prefix}4 n6 n6 vss vss ${nmos} ${tail}
${prefix}5 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}6 n11 n11 vdd vdd ${pmos} ${mir}
${prefix}7 n10 n6 vss vss ${nmos} ${tail}
${prefix}8 out ib n12 n12 ${nmos} ${sink}
${prefix}9 n13 ip n14 n14 ${nmos} ${inp}
${prefix}10 n11 im n14 n14 ${nmos} ${inp}
${prefix}11 n14 n7 n9 n9 ${nmos} ${tail}
${prefix}12 n12 n6 vss vss ${nmos} ${tail}
${prefix}13 n8 n9 vss vss ${nmos} ${tail}
${prefix}14 out n13 vdd vdd ${pmos} ${drive}
${prefix}15 n13 n11 vdd vdd ${pmos} ${mir}
${prefix}16 n7 n10 vdd vdd ${pmos} ${mir}
C17 n13 out 'ccpf*1p'
.ends lb_twostagea_a30_8

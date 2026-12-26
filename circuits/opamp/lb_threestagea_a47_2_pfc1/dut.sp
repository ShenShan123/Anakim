* Adapted from LOADBench, see docs/benchmarks.md for attribution and sizing changes.
.subckt lb_threestagea_a47_2_pfc1 ip im out bias vdd vss
Gb vdd ib cur='v(bias,vss)*10u/vd'
${prefix}1 n6 n6 vss vss ${nmos} ${tail}
${prefix}2 ib ib n6 n6 ${nmos} ${tail}
${prefix}3 n7 n7 vdd vdd ${pmos} ${mir}
${prefix}4 n8 n8 vdd vdd ${pmos} ${mir}
${prefix}5 n7 n6 vss vss ${nmos} ${tail}
${prefix}6 n8 n6 vss vss ${nmos} ${tail}
${prefix}7 n9 ib n10 n10 ${nmos} ${tail}
${prefix}8 n11 ib n12 n12 ${nmos} ${tail}
${prefix}9 n12 n6 vss vss ${nmos} ${tail}
${prefix}10 n10 n6 vss vss ${nmos} ${tail}
${prefix}11 n9 n8 n13 n13 ${pmos} ${mir}
${prefix}12 n11 n8 n14 n14 ${pmos} ${mir}
${prefix}13 n14 n11 vdd vdd ${pmos} ${mir}
${prefix}14 n13 n11 vdd vdd ${pmos} ${mir}
${prefix}15 n12 ip n15 n15 ${pmos} ${inp}
${prefix}16 n10 im n15 n15 ${pmos} ${inp}
${prefix}17 n15 n7 vdd vdd ${pmos} ${mir}
${prefix}18 n16 n16 vss vss ${nmos} ${tail}
${prefix}19 n16 n9 vdd vdd ${pmos} ${mir}
${prefix}20 n17 n7 vdd vdd ${pmos} ${mir}
${prefix}21 n17 n16 vss vss ${nmos} ${tail}
${prefix}22 out n17 vss vss ${nmos} ${sink}
${prefix}23 out n7 vdd vdd ${pmos} ${drive}
C24 n9 out 'ccpf*1p'
C25 n17 n9 'ccpf*1p'
.ends lb_threestagea_a47_2_pfc1

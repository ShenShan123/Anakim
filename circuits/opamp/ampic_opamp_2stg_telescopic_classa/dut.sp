* Adapted from V. Saxena, AMPICBench, CC BY-NC 4.0. See docs/source-audit.md.
.subckt ampic_opamp_2stg_telescopic_classa ip im out bias vdd vss
Ecm cm vss vdd vss 0.65
${prefix}3 n0 n0 vss vss ${nmos} ${tail}
G4 n1 vss cur='v(bias,vss)*20u/vd'
G5 vdd n0 cur='v(bias,vss)*20u/vd'
${prefix}6 n1 n1 vdd vdd ${pmos} ${mir}
${prefix}7 n2 n2 n3 vss ${nmos} ${tail}
${prefix}8 n4 n4 n5 vss ${nmos} ${tail}
${prefix}9 n5 n5 vss vss ${nmos} ${tail}
${prefix}10 n6 n3 vss vss ${nmos} ${tail}
${prefix}11 n7 n3 vss vss ${nmos} ${tail}
${prefix}12 n8 n3 vss vss ${nmos} ${tail}
${prefix}13 n9 n5 n6 vss ${nmos} ${tail}
${prefix}14 n10 n5 n7 vss ${nmos} ${tail}
${prefix}15 n3 n5 n8 vss ${nmos} ${tail}
${prefix}16 n9 n10 n11 vdd ${pmos} ${mir}
${prefix}17 n11 n9 vdd vdd ${pmos} ${mir}
${prefix}18 n4 n1 vdd vdd ${pmos} ${mir}
${prefix}19 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}20 n2 n1 vdd vdd ${pmos} ${mir}
${prefix}21 out n5 n12 vss ${nmos} ${sink}
${prefix}22 n12 n3 vss vss ${nmos} ${tail}
${prefix}23 out n13 vdd vdd ${pmos} ${drive}
${prefix}24 n14 n15 vdd vdd ${pmos} ${mir}
${prefix}25 n16 n15 vdd vdd ${pmos} ${mir}
${prefix}26 n17 n18 vdd vdd ${pmos} ${mir}
${prefix}27 n15 n10 n14 vdd ${pmos} ${mir}
${prefix}28 n13 n10 n16 vdd ${pmos} ${mir}
${prefix}29 n18 n10 n17 vdd ${pmos} ${mir}
${prefix}30 n18 n18 n19 vss ${nmos} ${tail}
${prefix}31 n19 cm n20 vss ${nmos} ${tail}
${prefix}32 n21 n5 n22 vss ${nmos} ${tail}
${prefix}33 n22 n3 vss vss ${nmos} ${tail}
${prefix}34 n20 n5 n23 vss ${nmos} ${tail}
${prefix}35 n24 ip n21 vss ${nmos} ${inp}
${prefix}36 n25 n3 vss vss ${nmos} ${tail}
${prefix}37 n26 im n21 vss ${nmos} ${inp}
${prefix}38 n21 n5 n25 vss ${nmos} ${tail}
${prefix}39 n13 n18 n24 vss ${nmos} ${tail}
${prefix}40 n15 n18 n26 vss ${nmos} ${tail}
${prefix}41 n23 n3 vss vss ${nmos} ${tail}
C42 n27 out 'ccpf*1p'
R43 n27 n13 1200
.ends ampic_opamp_2stg_telescopic_classa

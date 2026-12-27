* Analog Circuits SKY130, analogtobi_0643. See docs/source-audit.md.
.subckt gap_at_0643 vcont1 vdd vout1 vss
${prefix}1 vout1 n7 vss vss ${nmos} ${width}
${prefix}2 n7 n10 vss vss ${nmos} ${width}
${prefix}3 n10 n10 vss vss ${nmos} ${width}
${prefix}4 n4 vcont1 vss vss ${nmos} ${width}
${prefix}5 n8 vcont1 n4 n5 ${nmos} ${width}
${prefix}6 n9 n6 n4 n5 ${nmos} ${width}
${prefix}7 vout1 n7 vdd vdd ${pmos} ${mir}
${prefix}8 n7 n8 vcont1 vcont1 ${pmos} ${mir}
${prefix}9 n10 n9 vcont1 vcont1 ${pmos} ${mir}
${prefix}10 n9 n9 vcont1 vcont1 ${pmos} ${mir}
${prefix}11 n9 n8 vcont1 vcont1 ${pmos} ${mir}
${prefix}12 n8 n8 vcont1 vcont1 ${pmos} ${mir}
${prefix}13 n8 n9 vcont1 vcont1 ${pmos} ${mir}
C14 n6 vss 1p
R15 vcont1 n6 10k
.ends gap_at_0643

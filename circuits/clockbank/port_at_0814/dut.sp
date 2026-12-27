* Analog Circuits SKY130, analogtobi_0814. See docs/source-audit.md.
.subckt port_at_0814 ib1 vb1 vb111 vb2 vb3 vb4 vb5 vb6 vclk1 vclk2 vdd vout1 vss
R1 vout1 vss 10k
R2 n15 vss 10k
${prefix}3 n16 vb111 ib1 vss ${nmos} ${width}
${prefix}4 n18 n15 ib1 vss ${nmos} ${width}
${prefix}5 n20 vb2 n14 vss ${nmos} ${width}
${prefix}6 n17 vb2 n19 vss ${nmos} ${width}
${prefix}7 n14 n17 vss vss ${nmos} ${width}
${prefix}8 n19 n17 vss vss ${nmos} ${width}
${prefix}9 vout1 vb6 n22 vdd ${pmos} ${mir}
${prefix}10 vss vclk2 n22 vdd ${pmos} ${mir}
${prefix}11 n22 n20 vdd vdd ${pmos} ${mir}
${prefix}12 vout1 vb5 n21 vdd ${pmos} ${mir}
${prefix}13 vss vclk1 n21 vdd ${pmos} ${mir}
${prefix}14 n21 n20 vdd vdd ${pmos} ${mir}
${prefix}15 n15 vb4 n13 vdd ${pmos} ${mir}
${prefix}16 n13 n20 vdd vdd ${pmos} ${mir}
${prefix}17 n18 vb3 vdd vdd ${pmos} ${mir}
${prefix}18 n16 vb3 vdd vdd ${pmos} ${mir}
${prefix}19 n20 vb1 n16 vdd ${pmos} ${mir}
${prefix}20 n17 vb1 n18 vdd ${pmos} ${mir}
.ends port_at_0814

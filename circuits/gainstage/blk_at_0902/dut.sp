* Adapted from Analog Circuits SKY130. analogtobi_0902, core. See docs/blocks.md.
.subckt blk_at_0902 ib1 ib2 vb1 vb2 vb3 vb4 vdd vin1 vin2 vin3 vin4 vout1 vout2 vout3 vout4 vss
R1 n18 vss 10k
R2 n19 vss 10k
R3 vdd n22 10k
R4 vdd n23 10k
${prefix}5 n16 n16 vdd vdd ${pmos} ${mir}
${prefix}6 ib2 n16 vdd vdd ${pmos} ${mir}
${prefix}7 vout2 vin2 ib2 vdd ${pmos} ${mir}
${prefix}8 vout1 vin1 ib2 vdd ${pmos} ${mir}
${prefix}9 n17 vb4 ib2 vdd ${pmos} ${mir}
${prefix}10 n20 vb1 n22 vdd ${pmos} ${mir}
${prefix}11 n21 vb1 n23 vdd ${pmos} ${mir}
${prefix}12 ib1 n17 vss vss ${nmos} ${width}
${prefix}13 n16 vb3 ib1 vss ${nmos} ${width}
${prefix}14 vout4 vin4 ib1 vss ${nmos} ${width}
${prefix}15 vout3 vin3 ib1 vss ${nmos} ${width}
${prefix}16 n17 n17 vss vss ${nmos} ${width}
${prefix}17 n20 vb2 n18 vss ${nmos} ${width}
${prefix}18 n21 vb2 n19 vss ${nmos} ${width}
.ends blk_at_0902

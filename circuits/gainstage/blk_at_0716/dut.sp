* Adapted from Analog Circuits SKY130. analogtobi_0716, core. See docs/blocks.md.
.subckt blk_at_0716 ib1 ib2 ib3 ib4 ib5 vb1 vb2 vdd vin1 vin2 vout1 vout2 vss
R1 ib1 n14 10k
R2 vdd vout2 10k
R3 vdd vout1 10k
R4 ib4 n13 10k
C5 n14 vout2 1p
C6 n13 vout1 1p
${prefix}7 ib1 vb1 ib2 vss ${nmos} ${width}
${prefix}8 vout2 ib1 vss vss ${nmos} ${width}
${prefix}9 ib4 vb2 ib3 vss ${nmos} ${width}
${prefix}10 vout1 ib4 vss vss ${nmos} ${width}
${prefix}11 ib2 vin2 ib5 vdd ${pmos} ${mir}
${prefix}12 ib3 vin1 ib5 vdd ${pmos} ${mir}
.ends blk_at_0716

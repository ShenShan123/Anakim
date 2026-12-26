* Adapted from Analog Circuits SKY130. analogtobi_1039, core. See docs/blocks.md.
.subckt blk_at_1039 vb1 vclk1 vclk2 vclk3 vclk4 vdd vin1 vin2 vout1 vout2 vss
${prefix}1 vout2 vout2 vdd vdd ${pmos} ${mir}
${prefix}2 vout1 vout1 vdd vdd ${pmos} ${mir}
${prefix}3 vout1 n11 n14 vss ${nmos} ${width}
${prefix}4 n12 vb1 vss vss ${nmos} ${width}
${prefix}5 n13 vclk4 n12 vss ${nmos} ${width}
${prefix}6 n14 vclk3 n12 vss ${nmos} ${width}
${prefix}7 vout1 vout2 n13 vss ${nmos} ${width}
${prefix}8 vout2 vout1 n13 vss ${nmos} ${width}
${prefix}9 vout2 n15 n14 vss ${nmos} ${width}
${prefix}10 vout2 vclk2 n15 vss ${nmos} ${width}
${prefix}11 vout1 vclk1 vout2 vss ${nmos} ${width}
${prefix}12 vout1 vclk1 n11 vss ${nmos} ${width}
C13 n15 vin2 1p
C14 n11 vin1 1p
.ends blk_at_1039

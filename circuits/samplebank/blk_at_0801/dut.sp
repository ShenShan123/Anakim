* Adapted from Analog Circuits SKY130. analogtobi_0801, core. See docs/blocks.md.
.subckt blk_at_0801 ib1 vb1 vb2 vb3 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 n14 vclk2 vout1 vss ${nmos} ${width}
${prefix}2 n14 vclk1 vss vss ${nmos} ${width}
${prefix}3 n12 vclk2 vss vss ${nmos} ${width}
${prefix}4 n12 vclk1 vout1 vout1 ${nmos} ${width}
${prefix}5 vin1 vclk1 n10 vss ${nmos} ${width}
${prefix}6 n13 vout1 ib1 vss ${nmos} ${width}
${prefix}7 n15 vss ib1 vss ${nmos} ${width}
${prefix}8 vout1 vb2 n16 vss ${nmos} ${width}
${prefix}9 n11 vb2 n17 vss ${nmos} ${width}
${prefix}10 n10 vclk2 vss vss ${nmos} ${width}
${prefix}11 n16 n11 vss vss ${nmos} ${width}
${prefix}12 n17 n11 vss vss ${nmos} ${width}
C13 n14 vout1 1p
C14 vout1 n12 1p
C15 vout1 n10 1p
${prefix}16 n13 vb3 vdd vdd ${pmos} ${mir}
${prefix}17 n15 vb3 vdd vdd ${pmos} ${mir}
${prefix}18 vout1 vb1 n13 vdd ${pmos} ${mir}
${prefix}19 n11 vb1 n15 vdd ${pmos} ${mir}
.ends blk_at_0801

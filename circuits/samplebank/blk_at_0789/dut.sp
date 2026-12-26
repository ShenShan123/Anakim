* Adapted from Analog Circuits SKY130. analogtobi_0789, core. See docs/blocks.md.
.subckt blk_at_0789 ib1 vb1 vb2 vb3 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 vb1 n16 vdd ${pmos} ${mir}
${prefix}2 n15 vb1 n10 vdd ${pmos} ${mir}
${prefix}3 n16 vb3 vdd vdd ${pmos} ${mir}
${prefix}4 n10 vb3 vdd vdd ${pmos} ${mir}
${prefix}5 n13 vclk2 n14 vss ${nmos} ${width}
${prefix}6 vin1 vclk1 n13 vss ${nmos} ${width}
${prefix}7 n16 n14 ib1 vss ${nmos} ${width}
${prefix}8 n10 vss ib1 vss ${nmos} ${width}
${prefix}9 n11 n15 vss vss ${nmos} ${width}
${prefix}10 n12 n15 vss vss ${nmos} ${width}
${prefix}11 vout1 vb2 n11 vss ${nmos} ${width}
${prefix}12 n15 vb2 n12 vss ${nmos} ${width}
C13 n14 vout1 1p
C14 n13 vss 1p
.ends blk_at_0789

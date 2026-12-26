* Adapted from Analog Circuits SKY130. analogtobi_0800, core. See docs/blocks.md.
.subckt blk_at_0800 ib1 vb1 vb2 vb3 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 n12 vclk2 vss vss ${nmos} ${width}
${prefix}2 n12 vclk1 vout1 vout1 ${nmos} ${width}
${prefix}3 n14 vclk2 vout1 vss ${nmos} ${width}
${prefix}4 vin1 vclk1 n10 vss ${nmos} ${width}
${prefix}5 n13 n14 ib1 vss ${nmos} ${width}
${prefix}6 n15 vss ib1 vss ${nmos} ${width}
${prefix}7 vout1 vb2 n16 vss ${nmos} ${width}
${prefix}8 n11 vb2 n17 vss ${nmos} ${width}
${prefix}9 n10 vclk2 vss vss ${nmos} ${width}
${prefix}10 n16 n11 vss vss ${nmos} ${width}
${prefix}11 n17 n11 vss vss ${nmos} ${width}
C12 n14 n12 1p
C13 n14 n10 1p
C14 n14 vout1 1p
${prefix}15 n13 vb3 vdd vdd ${pmos} ${mir}
${prefix}16 n15 vb3 vdd vdd ${pmos} ${mir}
${prefix}17 vout1 vb1 n13 vdd ${pmos} ${mir}
${prefix}18 n11 vb1 n15 vdd ${pmos} ${mir}
.ends blk_at_0800

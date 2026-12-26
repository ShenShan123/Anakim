* Adapted from Analog Circuits SKY130. analogtobi_3310, core. See docs/blocks.md.
.subckt blk_at_3310 vb1 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 vss n9 vss ${nmos} ${width}
${prefix}2 vb1 n12 n9 vss ${nmos} ${width}
${prefix}3 n9 n7 vss vss ${nmos} ${width}
${prefix}4 vout1 vb1 vdd vdd ${pmos} ${mir}
${prefix}5 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}6 n7 n7 vss vss ${nmos} ${width}
${prefix}7 n7 n8 vdd vdd ${pmos} ${mir}
R8 n8 vss 10k
${prefix}9 n8 n8 vdd vdd ${pmos} ${mir}
${prefix}10 vin1 vclk1 n10 vss ${nmos} ${width}
${prefix}11 n11 vclk2 n12 vss ${nmos} ${width}
${prefix}12 n11 vclk1 vss vss ${nmos} ${width}
${prefix}13 n10 vclk2 vss vss ${nmos} ${width}
C14 n12 vout1 1p
C15 n11 n10 1p
.ends blk_at_3310

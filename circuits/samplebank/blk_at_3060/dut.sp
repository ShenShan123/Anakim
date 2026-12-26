* Adapted from Analog Circuits SKY130. analogtobi_3060, core. See docs/blocks.md.
.subckt blk_at_3060 vb1 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 n11 vss vss ${nmos} ${width}
${prefix}2 n11 n11 vss vss ${nmos} ${width}
${prefix}3 vout1 n11 n7 n12 ${pmos} ${mir}
${prefix}4 n11 vss n7 n12 ${pmos} ${mir}
${prefix}5 n7 n8 vdd vdd ${pmos} ${mir}
${prefix}6 n8 n9 vss vss ${nmos} ${width}
${prefix}7 n8 n8 vdd vdd ${pmos} ${mir}
${prefix}8 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}9 n9 vb1 vdd vdd ${pmos} ${mir}
R10 n13 vss 10k
${prefix}11 n9 n9 vss vss ${nmos} ${width}
${prefix}12 vb1 n9 n13 vss ${nmos} ${width}
${prefix}13 vin1 vclk1 n10 vss ${nmos} ${width}
${prefix}14 n10 vclk2 n11 vss ${nmos} ${width}
C15 n11 vout1 1p
C16 n10 vss 1p
.ends blk_at_3060

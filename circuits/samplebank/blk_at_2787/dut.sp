* Adapted from Analog Circuits SKY130. analogtobi_2787, core. See docs/blocks.md.
.subckt blk_at_2787 vb1 vb2 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 vss n12 vss ${nmos} ${width}
${prefix}2 vb1 n11 n12 vss ${nmos} ${width}
${prefix}3 n12 n8 vss vss ${nmos} ${width}
${prefix}4 vout1 vb1 vdd vdd ${pmos} ${mir}
${prefix}5 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}6 n8 n8 vss vss ${nmos} ${width}
${prefix}7 n8 n9 vdd vdd ${pmos} ${mir}
R8 vb2 vss 10k
${prefix}9 n9 n11 vb2 vss ${nmos} ${width}
${prefix}10 n11 vb2 vss vss ${nmos} ${width}
${prefix}11 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}12 n11 n9 vdd vdd ${pmos} ${mir}
${prefix}13 vin1 vclk1 n10 vss ${nmos} ${width}
${prefix}14 n10 vclk2 n11 vss ${nmos} ${width}
C15 n11 vout1 1p
C16 n10 vss 1p
.ends blk_at_2787

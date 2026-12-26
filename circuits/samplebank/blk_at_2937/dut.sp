* Adapted from Analog Circuits SKY130. analogtobi_2937, core. See docs/blocks.md.
.subckt blk_at_2937 vb1 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 n9 vss vss ${nmos} ${width}
${prefix}2 n7 vss n14 vss ${nmos} ${width}
${prefix}3 n8 n12 n14 vss ${nmos} ${width}
${prefix}4 n14 n9 vss vss ${nmos} ${width}
${prefix}5 n7 n8 vdd vdd ${pmos} ${mir}
${prefix}6 n8 n8 vdd vdd ${pmos} ${mir}
${prefix}7 vout1 n7 vdd vdd ${pmos} ${mir}
C8 vout1 n7 1p
${prefix}9 n9 n9 vss vss ${nmos} ${width}
${prefix}10 n9 n10 vdd vdd ${pmos} ${mir}
${prefix}11 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}12 vb1 n10 vdd vdd ${pmos} ${mir}
R13 n13 vss 10k
${prefix}14 vb1 vb1 vss vss ${nmos} ${width}
${prefix}15 n10 vb1 n13 vss ${nmos} ${width}
${prefix}16 vin1 vclk1 n11 vss ${nmos} ${width}
${prefix}17 n11 vclk2 n12 vss ${nmos} ${width}
C18 n12 vout1 1p
C19 n11 vss 1p
.ends blk_at_2937

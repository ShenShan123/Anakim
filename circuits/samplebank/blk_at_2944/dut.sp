* Adapted from Analog Circuits SKY130. analogtobi_2944, core. See docs/blocks.md.
.subckt blk_at_2944 vb1 vb2 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 n11 vss vss ${nmos} ${width}
${prefix}2 n9 vss n15 vss ${nmos} ${width}
${prefix}3 n10 n14 n15 vss ${nmos} ${width}
${prefix}4 n15 n11 vss vss ${nmos} ${width}
${prefix}5 n9 n10 vdd vdd ${pmos} ${mir}
${prefix}6 n10 n10 vdd vdd ${pmos} ${mir}
${prefix}7 vout1 n9 vdd vdd ${pmos} ${mir}
C8 vout1 n9 1p
${prefix}9 n11 n11 vss vss ${nmos} ${width}
${prefix}10 vb1 n12 vss vss ${nmos} ${width}
${prefix}11 n11 vb1 vdd vdd ${pmos} ${mir}
${prefix}12 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}13 vb2 n12 vss vss ${nmos} ${width}
${prefix}14 n8 n12 vss vss ${nmos} ${width}
${prefix}15 vb2 vb2 vdd vdd ${pmos} ${mir}
${prefix}16 n12 vb2 vdd vdd ${pmos} ${mir}
R17 n12 n8 10k
${prefix}18 vin1 vclk1 n13 vss ${nmos} ${width}
${prefix}19 n13 vclk2 n14 vss ${nmos} ${width}
C20 n14 vout1 1p
C21 n13 vss 1p
.ends blk_at_2944

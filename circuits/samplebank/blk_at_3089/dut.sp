* Adapted from Analog Circuits SKY130. analogtobi_3089, core. See docs/blocks.md.
.subckt blk_at_3089 vb1 vb2 vb3 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 vss n13 vss ${nmos} ${width}
${prefix}2 n15 n14 n13 vss ${nmos} ${width}
${prefix}3 n13 vb1 vss vss ${nmos} ${width}
${prefix}4 n15 n11 n10 vdd ${pmos} ${mir}
${prefix}5 vout1 n11 n9 vdd ${pmos} ${mir}
${prefix}6 n9 n15 vdd vdd ${pmos} ${mir}
${prefix}7 n10 n15 vdd vdd ${pmos} ${mir}
${prefix}8 n11 n12 vss vss ${nmos} ${width}
${prefix}9 n11 n11 vb2 vdd ${pmos} ${mir}
${prefix}10 vb2 vb2 vdd vdd ${pmos} ${mir}
${prefix}11 vb3 vb3 vdd vdd ${pmos} ${mir}
${prefix}12 n12 vb3 vdd vdd ${pmos} ${mir}
R13 n16 vss 10k
${prefix}14 n12 n12 vss vss ${nmos} ${width}
${prefix}15 vb3 n12 n16 vss ${nmos} ${width}
${prefix}16 vin1 vclk1 n13 vss ${nmos} ${width}
${prefix}17 n13 vclk2 n14 vss ${nmos} ${width}
C18 n14 vout1 1p
C19 n13 vss 1p
.ends blk_at_3089

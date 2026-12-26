* Adapted from Analog Circuits SKY130. analogtobi_2857, core. See docs/blocks.md.
.subckt blk_at_2857 vb1 vb2 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 vss n12 vss ${nmos} ${width}
${prefix}2 n10 n11 n12 vss ${nmos} ${width}
${prefix}3 n12 n8 vss vss ${nmos} ${width}
${prefix}4 n10 n13 n14 vdd ${pmos} ${mir}
${prefix}5 vout1 n13 n15 vdd ${pmos} ${mir}
${prefix}6 n15 n10 vdd vdd ${pmos} ${mir}
${prefix}7 n14 n10 vdd vdd ${pmos} ${mir}
${prefix}8 vb1 n8 vss vss ${nmos} ${width}
${prefix}9 n8 n8 vss vss ${nmos} ${width}
${prefix}10 n16 n9 vss vss ${nmos} ${width}
${prefix}11 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}12 n8 n16 vdd vdd ${pmos} ${mir}
${prefix}13 n16 n16 vdd vdd ${pmos} ${mir}
R14 n9 vss 10k
${prefix}15 vb2 n11 n9 vss ${nmos} ${width}
${prefix}16 n11 n9 vss vss ${nmos} ${width}
${prefix}17 vb2 vb2 vdd vdd ${pmos} ${mir}
${prefix}18 n11 vb2 vdd vdd ${pmos} ${mir}
${prefix}19 vin1 vclk1 n10 vss ${nmos} ${width}
${prefix}20 n10 vclk2 n11 vss ${nmos} ${width}
C21 n11 vout1 1p
C22 n10 vss 1p
.ends blk_at_2857

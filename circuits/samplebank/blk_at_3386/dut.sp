* Adapted from Analog Circuits SKY130. analogtobi_3386, core. See docs/blocks.md.
.subckt blk_at_3386 vb1 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 vss n10 vss ${nmos} ${width}
${prefix}2 n9 n16 n10 vss ${nmos} ${width}
${prefix}3 n10 n7 vss vss ${nmos} ${width}
${prefix}4 n9 n11 n12 vdd ${pmos} ${mir}
${prefix}5 vout1 n11 n13 vdd ${pmos} ${mir}
${prefix}6 n13 n9 vdd vdd ${pmos} ${mir}
${prefix}7 n12 n9 vdd vdd ${pmos} ${mir}
${prefix}8 vb1 n7 vss vss ${nmos} ${width}
${prefix}9 n7 n7 vss vss ${nmos} ${width}
${prefix}10 n18 n8 vss vss ${nmos} ${width}
${prefix}11 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}12 n7 n18 vdd vdd ${pmos} ${mir}
${prefix}13 n18 n18 vdd vdd ${pmos} ${mir}
R14 n8 n17 10k
R15 vdd n17 10k
R16 vdd n8 10k
${prefix}17 n17 n8 vss vss ${nmos} ${width}
${prefix}18 n8 n8 vss vss ${nmos} ${width}
${prefix}19 vin1 vclk1 n14 vss ${nmos} ${width}
${prefix}20 n15 vclk2 n16 vss ${nmos} ${width}
${prefix}21 n15 vclk1 vss vss ${nmos} ${width}
${prefix}22 n14 vclk2 vss vss ${nmos} ${width}
C23 n16 vout1 1p
C24 n15 n14 1p
.ends blk_at_3386

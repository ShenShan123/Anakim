* Adapted from Analog Circuits SKY130. analogtobi_2991, core. See docs/blocks.md.
.subckt blk_at_2991 vb1 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 n14 vss vss ${nmos} ${width}
${prefix}2 n14 n13 vss vss ${nmos} ${width}
${prefix}3 n13 n13 vss vss ${nmos} ${width}
${prefix}4 vout1 n8 vdd vdd ${pmos} ${mir}
${prefix}5 n12 n8 vdd vdd ${pmos} ${mir}
${prefix}6 n14 n11 n12 n15 ${pmos} ${mir}
${prefix}7 n13 vss n12 n15 ${pmos} ${mir}
C8 vout1 n14 1p
${prefix}9 vb1 vb1 vss vss ${nmos} ${width}
${prefix}10 n8 n9 vss vss ${nmos} ${width}
${prefix}11 vb1 n8 vdd vdd ${pmos} ${mir}
${prefix}12 n8 n8 vdd vdd ${pmos} ${mir}
R13 n7 vss 10k
R14 vdd n9 10k
${prefix}15 n9 n9 n7 vss ${nmos} ${width}
${prefix}16 vin1 vclk1 n10 vss ${nmos} ${width}
${prefix}17 n10 vclk2 n11 vss ${nmos} ${width}
C18 n11 vout1 1p
C19 n10 vss 1p
.ends blk_at_2991

* Adapted from Analog Circuits SKY130. analogtobi_2951, core. See docs/blocks.md.
.subckt blk_at_2951 vb1 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 n10 vss vss ${nmos} ${width}
${prefix}2 n7 vss n14 vss ${nmos} ${width}
${prefix}3 n9 n13 n14 vss ${nmos} ${width}
${prefix}4 n14 n10 vss vss ${nmos} ${width}
${prefix}5 n7 n9 vdd vdd ${pmos} ${mir}
${prefix}6 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}7 vout1 n7 vdd vdd ${pmos} ${mir}
C8 vout1 n7 1p
${prefix}9 n10 n10 vss vss ${nmos} ${width}
${prefix}10 vb1 n11 vss vss ${nmos} ${width}
${prefix}11 n10 vb1 vdd vdd ${pmos} ${mir}
${prefix}12 vb1 vb1 vdd vdd ${pmos} ${mir}
R13 n8 vss 10k
R14 vdd n11 10k
${prefix}15 n11 n11 n8 vss ${nmos} ${width}
${prefix}16 vin1 vclk1 n12 vss ${nmos} ${width}
${prefix}17 n12 vclk2 n13 vss ${nmos} ${width}
C18 n13 vout1 1p
C19 n12 vss 1p
.ends blk_at_2951

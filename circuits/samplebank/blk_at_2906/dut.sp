* Adapted from Analog Circuits SKY130. analogtobi_2906, core. See docs/blocks.md.
.subckt blk_at_2906 vb1 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 n11 n10 n14 ${pmos} ${mir}
${prefix}2 n12 vss n10 n14 ${pmos} ${mir}
${prefix}3 n10 n8 vdd vdd ${pmos} ${mir}
${prefix}4 vout1 n13 n16 vss ${nmos} ${width}
${prefix}5 n12 n13 n15 vss ${nmos} ${width}
${prefix}6 n16 n12 vss vss ${nmos} ${width}
${prefix}7 n15 n12 vss vss ${nmos} ${width}
${prefix}8 n8 n9 vss vss ${nmos} ${width}
${prefix}9 n8 n8 vdd vdd ${pmos} ${mir}
${prefix}10 vb1 n9 vss vss ${nmos} ${width}
${prefix}11 n7 n9 vss vss ${nmos} ${width}
${prefix}12 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}13 n9 vb1 vdd vdd ${pmos} ${mir}
R14 n9 n7 10k
${prefix}15 vin1 vclk1 n10 vss ${nmos} ${width}
${prefix}16 n10 vclk2 n11 vss ${nmos} ${width}
C17 n11 vout1 1p
C18 n10 vss 1p
.ends blk_at_2906

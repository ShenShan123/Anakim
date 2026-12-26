* Adapted from Analog Circuits SKY130. analogtobi_2797, core. See docs/blocks.md.
.subckt blk_at_2797 vb1 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 vout1 vss n12 vss ${nmos} ${width}
${prefix}2 n7 n11 n12 vss ${nmos} ${width}
${prefix}3 n12 n8 vss vss ${nmos} ${width}
${prefix}4 vout1 n7 vdd vdd ${pmos} ${mir}
${prefix}5 n7 n7 vdd vdd ${pmos} ${mir}
${prefix}6 n8 n8 vss vss ${nmos} ${width}
${prefix}7 n7 n9 vss vss ${nmos} ${width}
${prefix}8 n8 n7 vdd vdd ${pmos} ${mir}
${prefix}9 n7 n7 vdd vdd ${pmos} ${mir}
R10 n9 vss 10k
${prefix}11 vb1 n11 n9 vss ${nmos} ${width}
${prefix}12 n11 n9 vss vss ${nmos} ${width}
${prefix}13 vb1 vb1 vdd vdd ${pmos} ${mir}
${prefix}14 n11 vb1 vdd vdd ${pmos} ${mir}
${prefix}15 vin1 vclk1 n10 vss ${nmos} ${width}
${prefix}16 n10 vclk2 n11 vss ${nmos} ${width}
C17 n11 vout1 1p
C18 n10 vss 1p
.ends blk_at_2797

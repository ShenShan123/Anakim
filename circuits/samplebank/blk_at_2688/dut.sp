* Adapted from Analog Circuits SKY130. analogtobi_2688, core. See docs/blocks.md.
.subckt blk_at_2688 vb1 vclk1 vclk2 vdd vin1 vout1 vss
${prefix}1 n14 n14 vss vss ${nmos} ${width}
${prefix}2 vout1 n14 vss vss ${nmos} ${width}
${prefix}3 n13 vss n12 vss ${nmos} ${width}
${prefix}4 n9 n10 n12 vss ${nmos} ${width}
${prefix}5 n12 n7 vss vss ${nmos} ${width}
${prefix}6 n14 n9 vdd vdd ${pmos} ${mir}
${prefix}7 vout1 n13 vdd vdd ${pmos} ${mir}
${prefix}8 n13 n13 vdd vdd ${pmos} ${mir}
${prefix}9 n9 n9 vdd vdd ${pmos} ${mir}
${prefix}10 n7 n7 vss vss ${nmos} ${width}
${prefix}11 n7 n8 vdd vdd ${pmos} ${mir}
${prefix}12 n8 n8 vdd vdd ${pmos} ${mir}
${prefix}13 vb1 n8 vdd vdd ${pmos} ${mir}
R14 n11 vss 10k
${prefix}15 vb1 vb1 vss vss ${nmos} ${width}
${prefix}16 n8 vb1 n11 vss ${nmos} ${width}
${prefix}17 vin1 vclk1 n9 vss ${nmos} ${width}
${prefix}18 n9 vclk2 n10 vss ${nmos} ${width}
C19 n10 vout1 1p
C20 n9 vss 1p
.ends blk_at_2688

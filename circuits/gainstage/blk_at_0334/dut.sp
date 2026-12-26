* Adapted from Analog Circuits SKY130. analogtobi_0334, core. See docs/blocks.md.
.subckt blk_at_0334 vb1 vb2 vdd vin1 vin2 vout1 vout2 vss
${prefix}1 vout2 vb2 vss vss ${nmos} ${width}
${prefix}2 vout1 vb2 vss vss ${nmos} ${width}
${prefix}3 vout2 vb1 vdd vin2 ${pmos} ${mir}
${prefix}4 vout1 vb1 vdd vin1 ${pmos} ${mir}
.ends blk_at_0334

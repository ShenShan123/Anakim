* Analog Circuits SKY130, analogtobi_0752. See docs/source-audit.md.
.subckt gap_at_0752 vclk1 vclk2 vdd vin1 vout1 vss
R1 vout1 vss 10k
C2 n6 vss 1p
${prefix}3 n6 vclk2 n6 vss ${nmos} ${width}
${prefix}4 vin1 vclk1 n6 vss ${nmos} ${mir}
${prefix}5 vdd n6 vout1 vss ${nmos} ${mir}
.ends gap_at_0752

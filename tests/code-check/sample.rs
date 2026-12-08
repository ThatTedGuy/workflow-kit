// Sample Rust file for the code check tests.
pub struct Parser<'a> {
    text: &'a str,
}

impl<'a> Parser<'a> {
    pub fn first_word(&self, sep: char) -> &'a str {
        let quote = '{';
        let raw = "a { b";
        match self.text.find(sep) {
            Some(i) => &self.text[..i],
            None => self.text,
        }
    }

    fn short(&self) -> usize {
        1
    }
}

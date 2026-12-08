// Sample C# file for the code check tests.
using System;

namespace Kit.Samples
{
    [Serializable]
    public class Inventory
    {
        private readonly int[] slots = { 1, 2, 3 };
        public int Count { get; set; }

        public Inventory(int size) : base()
        {
            Count = size;
        }

        public string Describe(int index)
        {
            var text = "{ not a brace }";
            var verbatim = @"C:\path\{";
            Func<int, int> twice = x => { return x * 2; };
            var total = twice(index);
            if (total > 3)
            {
                text = $"{total} items";
            }
            return text + verbatim;
        }
    }
}

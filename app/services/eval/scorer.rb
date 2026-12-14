# frozen_string_literal: true

module Eval
  class Scorer
    Result = Data.define(
      :tp, :fp, :fn, :precision, :recall, :f1, :fence_counter, :parsed,
      :false_positives, :false_negatives
    )

    def self.call(expected:, predicted: nil, raw: nil)
      new(expected: expected, predicted: predicted, raw: raw).call
    end

    def initialize(expected:, predicted: nil, raw: nil)
      @expected = Array(expected)
      @predicted = predicted
      @raw = raw
    end

    def call
      parsed = if @raw
        Prediction.parse(@raw)
      else
        Prediction.from_events(@predicted)
      end

      tp, fp, fn, false_positives, false_negatives = count(parsed.events, @expected)
      false_positives.concat(parsed.dropped_events)
      fp += parsed.dropped

      precision = metric_precision(tp, fp)
      recall = metric_recall(tp, fn)
      f1 = metric_f1(precision, recall)

      Result.new(
        tp: tp,
        fp: fp,
        fn: fn,
        precision: precision,
        recall: recall,
        f1: f1,
        fence_counter: parsed.fence_counter,
        parsed: parsed.parsed,
        false_positives: false_positives,
        false_negatives: false_negatives
      )
    end

    private

    def count(predicted, expected)
      used_expected = {}
      tp = 0
      false_positives = []

      predicted.each do |prediction|
        index = expected.each_index.find do |i|
          !used_expected[i] && Match.hit?(prediction, expected[i])
        end

        if index
          used_expected[index] = true
          tp += 1
        else
          false_positives << prediction
        end
      end

      false_negatives = expected.each_index.reject { |i| used_expected[i] }.map { |i| expected[i] }
      fp = predicted.size - tp
      fn = expected.size - tp
      [ tp, fp, fn, false_positives, false_negatives ]
    end

    def metric_precision(tp, fp)
      return nil if tp + fp == 0

      tp.to_f / (tp + fp)
    end

    def metric_recall(tp, fn)
      return nil if tp + fn == 0

      tp.to_f / (tp + fn)
    end

    def metric_f1(precision, recall)
      return nil if precision.nil? || recall.nil?
      return 0.0 if precision + recall == 0

      2 * precision * recall / (precision + recall)
    end
  end
end
